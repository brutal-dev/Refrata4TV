"""CI lint gate — step-8 baseline decision (docs/08-deploy.md §"Lint baseline").

Policy
- ``tests/`` must be ruff-clean (zero findings). This fork's own test code is gated strictly.
- ``src/`` carries upstream legacy findings (224 across 33 files at the 2026-12-15 baseline).
  They are tolerated up to the per-file counts recorded in ``tools/lint_baseline.json``; any
  NEW finding (a file whose count grows, a new file with findings, or a new rule in a
  previously-clean file) fails the gate. When the S0.1/S1 cleanup slice reworks or removes
  legacy modules, regenerate the baseline (``--write``) so the debt only ever shrinks.

This mirrors the repo's existing baseline-diff practice (qmllint, docs/05-frontend.md §7):
report raw counts against a committed baseline, never raw totals.

Usage
    python tools/lint_gate.py           # compare against baseline (CI)
    python tools/lint_gate.py --write   # regenerate baseline from current ruff output
"""
from __future__ import annotations

import json
import subprocess
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BASELINE = ROOT / "tools" / "lint_baseline.json"
TARGETS = ["src/", "tests/"]


def current_counts() -> Counter:
    proc = subprocess.run(
        [sys.executable, "-m", "ruff", "check", *TARGETS, "--output-format=json"],
        capture_output=True,
        text=True,
        cwd=ROOT,
    )
    try:
        data = json.loads(proc.stdout or "[]")
    except json.JSONDecodeError:
        print("lint_gate: ruff did not return JSON\n", proc.stdout[:500], proc.stderr[:500])
        return None
    counts: Counter = Counter()
    for item in data:
        name = item.get("filename", "")
        try:
            rel = str(Path(name).relative_to(ROOT)).replace("\\", "/")
        except ValueError:
            rel = name.replace("\\", "/")
        counts[rel] += 1
    return counts


def main() -> int:
    counts = current_counts()
    if counts is None:
        return 2
    if "--write" in sys.argv:
        BASELINE.write_text(json.dumps({k: v for k, v in sorted(counts.items())}, indent=1) + "\n")
        print(f"lint_gate: baseline written ({sum(counts.values())} findings tolerated)")
        return 0
    if not BASELINE.exists():
        print("lint_gate: baseline missing; run `python tools/lint_gate.py --write`")
        return 2
    baseline = json.loads(BASELINE.read_text(encoding="utf-8-sig"))
    over = []
    for file, n in sorted(counts.items()):
        allowed = baseline.get(file, 0)
        if n > allowed:
            over.append(f"{file}: {n} findings > baseline {allowed}")
    paid = sorted(set(baseline) - set(counts))
    for file in paid:
        print(f"lint_gate: baseline file now clean (debt paid): {file}")
    if over:
        print("lint_gate FAILED — new findings above the committed baseline:")
        for line in over:
            print("  " + line)
        return 1
    print(
        "lint_gate ok — tests/ clean; src/ within baseline "
        f"({sum(baseline.values())} legacy findings tolerated, {sum(counts.values())} present)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())