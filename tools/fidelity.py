"""Design-fidelity loop: render the TV shell per screen, capture the window with ffmpeg
(`gdigrab title=`), and diff against frozen Figma frame screenshots with numpy per region.

References live in `design/fidelity/ref/<name>.png` — native 1920x1080 renders of the frozen
Figma frames, captured via the Figma MCP (`get_screenshot`) and committed like the baseline
captures. This tool captures the running harness (via `refrata.tvshell.build`, the exact
same bootstrap) into `design/fidelity/capture/`, center-crops to the reference size, and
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
SUFFIX = "-fidelity"
TITLE = f"{BASE_TITLE} {SUFFIX}"
# (name, tab index in TvShell, Figma node id) — frames 02-08 per the frozen baseline set.
SCREENS = [
    ("02-home", 0, "23:180"),
    ("04-videos", 1, "9:2"),
    ("05-musicas", 2, "11:106"),
    ("06-aseguir", 3, "19:134"),
    ("08-historico", 4, "19:240"),
    ("07-streams", 5, "19:192"),
]
GRID = (8, 6)


def client_box(hwnd: int) -> tuple[int, int, int, int]:
    """The window's client rect in primary-screen pixels: gdigrab's desktop capture starts at
    the primary top-left (0,0), so the caller moves the window there first and we crop with
    plain screen coordinates (no virtual-origin subtraction)."""
    import ctypes
    from ctypes import wintypes
    u = ctypes.windll.user32
    rect = wintypes.RECT()
    u.GetClientRect(hwnd, ctypes.byref(rect))
    u.ClientToScreen(hwnd, ctypes.byref(rect))
    return rect.left, rect.top, rect.right, rect.bottom


def capture(ffmpeg: str, dest: Path, hwnd: int) -> None:
    """Grab the whole desktop and crop the harness window's client rect: no title matching,
    no dependence on per-window surface capture; the window is brought to front first."""
    import ctypes
    from PIL import Image
    u = ctypes.windll.user32
    u.SetForegroundWindow(hwnd)
    # park at the primary top-left (0,0) so the desktop capture (origin 0,0) aligns with the
    # crop box; the harness keeps the client at exactly 1920x1080 (tvshell.build)
    u.SetWindowPos(hwnd, 0, 0, 0, 0, 0, 0x0001 | 0x0040)   # SWP_NOSIZE | SWP_SHOWWINDOW
    time.sleep(0.6)
    tmp = dest.with_suffix(".full.png")
    p = subprocess.run(
        [ffmpeg, "-y", "-f", "gdigrab", "-framerate", "30", "-i", "desktop",
         "-frames:v", "1", str(tmp)],
        capture_output=True, timeout=30,
    )
    if p.returncode != 0:
        raise RuntimeError(f"ffmpeg capture failed ({p.returncode}): "
                           + p.stderr.decode("utf8", "replace")[-400:])
    box = client_box(hwnd)
    full = Image.open(tmp)
    log(f"capture {full.size} box {box}")
    full.crop(box).save(dest)
    tmp.unlink(missing_ok=True)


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

    # The harness runs as its own process with a real event loop (the window only paints
    # with one); this script drives it through a command file and captures from outside.
    import json
    import subprocess as sp
    ctl_file = ROOT / "build" / "fidelity-ctl.jsonl"
    ctl_file.parent.mkdir(parents=True, exist_ok=True)
    ctl_file.write_text("", encoding="utf8")
    env = dict(os.environ)
    env["PYTHONPATH"] = str(ROOT / "src")
    env["REFRATA_TV_TITLE_SUFFIX"] = SUFFIX
    env["REFRATA_TV_CONTROL_FILE"] = str(ctl_file)
    log("spawning harness")
    proc = sp.Popen([sys.executable, "-m", "refrata.tvshell"], cwd=str(ROOT), env=env)

    # The harness writes its HWND next to the control file; no window enumeration here
    # (GetWindowTextW over the desktop can block on unrelated windows).
    hwnd_file = ctl_file.with_name(ctl_file.stem + "-hwnd.txt")
    hwnd_file.unlink(missing_ok=True)
    hwnd = None
    deadline = time.time() + 25
    while time.time() < deadline and hwnd is None:
        try:
            hwnd = int(hwnd_file.read_text(encoding="utf8").strip())
        except (OSError, ValueError):
            time.sleep(0.3)
    if not hwnd:
        log("harness window never appeared")
        proc.kill()
        return 1
    log(f"window hwnd={hwnd}")

    def send(cmd: dict) -> None:
        with open(ctl_file, "a", encoding="utf8") as f:
            f.write(json.dumps(cmd) + "\n")

    rows = []
    for name, tab, _node in SCREENS:
        if only and name[:2] not in only:
            continue
        ref = ref_dir / f"{name}.png"
        if not ref.exists():
            rows.append((name, None, "reference missing"))
            continue
        send({"cmd": "tab", "value": tab})
        time.sleep(1.2)
        cap = cap_dir / f"{name}.png"
        capture(args.ffmpeg, cap, hwnd)
        log(f"captured {name}")
        heat = heat_dir / f"{name}-heat.png"
        res = diff(ref, cap, heat)
        if res is None:
            rows.append((name, None, "size mismatch"))
        else:
            rows.append((name, res, res.get("note", "")))
            print(f"{name}: mean={res['mean']} p95={res['p95']} worst={res['worst_region']} {res.get('note','')}")
    send({"cmd": "quit"})
    try:
        proc.wait(timeout=10)
    except sp.TimeoutExpired:
        proc.kill()

    report = ["# Design fidelity report", "",
              "| screen | mean err | p95 | worst region (8x6) | note |",
              "|---|---|---|---|---|"]
    for name, res, note in rows:
        if res:
            report.append(f"| {name} | {res['mean']} | {res['p95']} | {res['worst_region']} | {note} |")
        else:
            report.append(f"| {name} | - | - | - | {note} |")
    (ROOT / "design" / "fidelity" / "REPORT.md").write_text("\n".join(report) + "\n", encoding="utf8")
    print("report:", ROOT / "design" / "fidelity" / "REPORT.md")
    return 0


if __name__ == "__main__":
    sys.exit(main())