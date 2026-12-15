"""Design-fidelity loop: render the TV shell per screen, capture the window with ffmpeg
(`gdigrab title=`), and diff against frozen Figma frame screenshots with numpy per region.

References live in `design/fidelity/ref/<name>.png` — native 1920x1080 renders of the frozen
Figma frames, captured via the Figma MCP (`get_screenshot`) and committed like the baseline
captures. This tool captures the running harness by WINDOW TITLE (`gdigrab title=`, the window
surface itself — immune to monitor topology), which lands exactly the 1920x1080 client, and
reports per-screen mean/p95 pixel error plus an 8x6 region grid, with heatmaps in
`design/fidelity/heat/` and a summary in `design/fidelity/REPORT.md`.

Dev-only: never shipped, not imported by the app. Needs ffmpeg (PATH or --ffmpeg) and
numpy (requirements-dev.txt).

    python tools/fidelity.py [--ffmpeg path] [--only 02,04]
"""
from __future__ import annotations

import argparse
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

BASE_TITLE = "Refrata4TV - TV shell (desktop harness, keyboard = D-pad)"   # exact, ASCII-only
# Each screen gets a fresh harness process with a unique title suffix: a stale harness window
# from an earlier run (same title) would otherwise win the gdigrab title= match and freeze the
# captures on whatever screen it was left on (observed 2026-12-15: every capture identical).
# (name, command, Figma node id) — frames 02-08 per the frozen baseline set, then the two
# player stages (command "play" opens demoMedia[idx]: 0 = gif/video stage, 1 = wav/music stage).
SCREENS = [
    ("02-home", {"cmd": "tab", "value": 0}, "23:180"),
    ("04-videos", {"cmd": "tab", "value": 1}, "9:2"),
    ("05-musicas", {"cmd": "tab", "value": 2}, "11:106"),
    ("06-aseguir", {"cmd": "tab", "value": 3}, "19:134"),
    ("08-historico", {"cmd": "tab", "value": 4}, "19:240"),
    ("07-streams", {"cmd": "tab", "value": 5}, "19:192"),
    ("16-player-video", {"cmd": "play", "value": 0}, "13:180"),
    ("18-player-musica", {"cmd": "play", "value": 1}, "13:239"),
]
GRID = (8, 6)


def capture(ffmpeg: str, dest: Path, title: str) -> None:
    """Grab the harness window BY TITLE: gdigrab's title= mode copies the window surface
    itself, so monitor topology and DWM composition cannot misalign a desktop crop (the old
    desktop+crop path landed the window on the wrong monitor on multi-monitor setups).
    Verified 2026-12-15: the shot is exactly the 1920x1080 client, occlusion-proof."""
    p = subprocess.run(
        [ffmpeg, "-y", "-f", "gdigrab", "-framerate", "30", "-i", f"title={title}",
         "-frames:v", "1", str(dest)],
        capture_output=True, timeout=30,
    )
    if p.returncode != 0:
        raise RuntimeError(f"ffmpeg capture failed ({p.returncode}): "
                           + p.stderr.decode("utf8", "replace")[-400:])
    from PIL import Image
    log(f"capture {dest.name} {Image.open(dest).size}")


def diff(ref: Path, cap: Path, heat: Path):
    import numpy as np
    from PIL import Image
    a_img = Image.open(ref).convert("RGB")
    b_img = Image.open(cap).convert("RGB")
    w, h = a_img.size
    cw, ch = b_img.size
    x, y = max(0, (cw - w) // 2), max(0, (ch - h) // 2)
    b_img = b_img.crop((x, y, min(cw, x + w), min(ch, y + h)))
    note = ""
    if b_img.size != (w, h):
        # the harness client rect can come back a hair off the design canvas (Qt re-manages
        # outer size); scale the crop to the reference and SAY SO in the report
        note = f"capture {b_img.width}x{b_img.height} scaled"
        b_img = b_img.resize((w, h))
    a = np.asarray(a_img, dtype=np.int16)
    b = np.asarray(b_img, dtype=np.int16)
    d = np.abs(a - b).mean(axis=2)          # per-pixel mean over RGB
    regions = []
    gh, gw = h // GRID[1], w // GRID[0]
    for ry in range(GRID[1]):
        row = []
        for rx in range(GRID[0]):
            cell = d[ry * gh:(ry + 1) * gh, rx * gw:(rx + 1) * gw]
            row.append(round(float(cell.mean()), 1))
        regions.append(row)
    from PIL import Image as I
    I.fromarray(np.clip(d * 4, 0, 255).astype(np.uint8), mode="L").save(heat)
    return {
        "mean": round(float(d.mean()), 2),
        "p95": round(float(np.percentile(d, 95)), 2),
        "worst_region": max(max(r) for r in regions),
        "regions": regions,
        "note": note,
    }


_LOG = None


def log(msg: str) -> None:
    """Progress line to build/fidelity.log (flushed): readable mid-run, unlike a piped stdout."""
    global _LOG
    if _LOG is None:
        _LOG = open(ROOT / "build" / "fidelity.log", "w", encoding="utf8")
    _LOG.write(msg + "\n")
    _LOG.flush()
    print(msg, flush=True)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--ffmpeg", default="ffmpeg")
    ap.add_argument("--only", default="")
    args = ap.parse_args()
    only = set(args.only.split(",")) if args.only else None

    ref_dir = ROOT / "design" / "fidelity" / "ref"
    cap_dir = ROOT / "design" / "fidelity" / "capture"
    heat_dir = ROOT / "design" / "fidelity" / "heat"
    for d in (cap_dir, heat_dir):
        d.mkdir(parents=True, exist_ok=True)

    # One harness process PER SCREEN: a fresh process that receives exactly one command
    # captures reliably. (Observed 2026-12-15: with a single process fed several commands
    # the control log showed every command processed, yet the window never left its first
    # screen — one command per process is the pattern that verifiably paints.)
    import json
    import subprocess as sp

    def run_screen(name: str, cmd: dict, cap: Path, heat: Path, ref: Path):
        suffix = f"-fid{int(time.time() * 1000) % 1000000:06d}"
        title = f"{BASE_TITLE} {suffix}"
        ctl_file = ROOT / "build" / f"fidelity-ctl-{suffix[1:]}.jsonl"
        ctl_file.write_text("", encoding="utf8")
        env = dict(os.environ)
        env["PYTHONPATH"] = str(ROOT / "src")
        env["REFRATA_TV_TITLE_SUFFIX"] = suffix
        env["REFRATA_TV_CONTROL_FILE"] = str(ctl_file)
        log(f"spawning harness for {name}")
        proc = sp.Popen([sys.executable, "-m", "refrata.tvshell"], cwd=str(ROOT), env=env)
        hwnd_file = ctl_file.with_name(ctl_file.stem + "-hwnd.txt")
        hwnd_file.unlink(missing_ok=True)
        deadline = time.time() + 25
        while time.time() < deadline and not hwnd_file.exists():
            time.sleep(0.3)
        if not hwnd_file.exists():
            proc.kill()
            return None, "harness never appeared"
        with open(ctl_file, "a", encoding="utf8") as f:
            f.write(json.dumps(cmd) + "\n")
        time.sleep(2.5 if cmd.get("cmd") == "play" else 1.2)
        capture(args.ffmpeg, cap, title)
        log(f"captured {name}")
        with open(ctl_file, "a", encoding="utf8") as f:
            f.write(json.dumps({"cmd": "quit"}) + "\n")
        try:
            proc.wait(timeout=10)
        except sp.TimeoutExpired:
            proc.kill()
        ctl_file.unlink(missing_ok=True)
        hwnd_file.unlink(missing_ok=True)
        return diff(ref, cap, heat), ""

    rows = []
    for name, cmd, _node in SCREENS:
        if only and name[:2] not in only:
            continue
        ref = ref_dir / f"{name}.png"
        if not ref.exists():
            rows.append((name, None, "reference missing"))
            continue
        cap = cap_dir / f"{name}.png"
        heat = heat_dir / f"{name}-heat.png"
        res, note = run_screen(name, cmd, cap, heat, ref)
        if res is None:
            rows.append((name, None, note))
        else:
            rows.append((name, res, res.get("note", "")))
            print(f"{name}: mean={res['mean']} p95={res['p95']} worst={res['worst_region']} {res.get('note','')}")

    report = ["# Design fidelity report", "",
              "| screen | mean err | p95 | worst region (8x6) | note |",
              "|---|---|---|---|---|"]
    for name, res, note in rows:
        if res:
            report.append(f"| {name} | {res['mean']} | {res['p95']} | {res['worst_region']} | {note} |")
        else:
            report.append(f"| {name} | - | - | - | {note} |")
    report.append("")
    report.append("## Region grid (mean error per 8x6 cell, rows top-to-bottom)")
    for name, res, _note in rows:
        if res:
            report.append(f"\n{name}\n```\n" + "\n".join(
                " ".join(f"{v:5.1f}" for v in row) for row in res["regions"]) + "\n```")
    (ROOT / "design" / "fidelity" / "REPORT.md").write_text("\n".join(report) + "\n", encoding="utf8")
    print("report:", ROOT / "design" / "fidelity" / "REPORT.md")
    return 0


if __name__ == "__main__":
    sys.exit(main())