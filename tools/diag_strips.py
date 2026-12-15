"""Side-by-side strips for design-fidelity inspection: for every screen, stack the reference
frame and the harness capture on the worst 8x6 region cell (and the top bar), so a human can
see WHAT differs (font AA, icon glyph, asset) instead of only a mean error.

Dev-only. Needs numpy + Pillow.

    python tools/diag_strips.py            # after tools/fidelity.py
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
REF = ROOT / "design" / "fidelity" / "ref"
CAP = ROOT / "design" / "fidelity" / "capture"
HEAT = ROOT / "design" / "fidelity" / "heat"
OUT = ROOT / "design" / "fidelity" / "diag"
GRID = (8, 6)


def worst_cell(heat: Path) -> tuple[int, int]:
    """The 8x6 cell with the largest mean error in the heatmap."""
    a = np.asarray(Image.open(heat).convert("L"), dtype=np.int16)
    h, w = a.shape
    gh, gw = h // GRID[1], w // GRID[0]
    best, bx, by = -1, 0, 0
    for ry in range(GRID[1]):
        for rx in range(GRID[0]):
            v = float(a[ry * gh:(ry + 1) * gh, rx * gw:(rx + 1) * gw].mean())
            if v > best:
                best, bx, by = v, rx, ry
    return bx * gw, by * gh


def strip(ref: Image.Image, cap: Image.Image, box: tuple[int, int, int, int], label: str) -> Image.Image:
    """ref on top, capture below, same crop, separated by a labelled band."""
    pad = 24
    x0, y0, x1, y1 = box
    x0, y0 = max(0, x0 - pad), max(0, y0 - pad)
    x1, y1 = min(ref.width, x1 + pad), min(ref.height, y1 + pad)
    w, h = x1 - x0, y1 - y0
    out = Image.new("RGB", (w, h * 2 + 24), (24, 24, 28))
    out.paste(ref.crop((x0, y0, x1, y1)), (0, 0))
    out.paste(cap.crop((x0, y0, x1, y1)), (0, h + 24))
    d = ImageDraw.Draw(out)
    d.text((8, h + 6), f"{label}   |   above: REFERENCE (Figma)   below: HARNESS capture",
           fill=(255, 255, 255))
    return out


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    names = sorted(p.stem for p in REF.glob("*.png"))
    for name in names:
        ref = Image.open(REF / f"{name}.png").convert("RGB")
        cap = Image.open(CAP / f"{name}.png").convert("RGB")
        heat = HEAT / f"{name}-heat.png"
        pieces = []
        if heat.exists():
            x, y = worst_cell(heat)
            pieces.append(strip(ref, cap, (x, y, x + ref.width // GRID[0], y + ref.height // GRID[1]),
                                f"{name}: worst region"))
        pieces.append(strip(ref, cap, (0, 0, ref.width, 96), f"{name}: top bar"))
        canvas = Image.new("RGB", (max(p.width for p in pieces), sum(p.height + 12 for p in pieces)), (12, 12, 14))
        y = 0
        for p in pieces:
            canvas.paste(p, (0, y))
            y += p.height + 12
        canvas.save(OUT / f"{name}-strip.png")
        print("wrote", OUT / f"{name}-strip.png")
    return 0


if __name__ == "__main__":
    sys.exit(main())