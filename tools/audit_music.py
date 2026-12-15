"""Geometry audit of the music stage capture vs frame 18 design deltas (numpy, no deps beyond numpy)."""
import struct
import sys

import numpy as np

png = sys.argv[1] if len(sys.argv) > 1 else "build/stage7.png"
raw = sys.argv[2] if len(sys.argv) > 2 else "build/stage7.raw"
with open(png, "rb") as f:
    d = f.read(33)
w, h = struct.unpack(">II", d[16:24])
with open(raw, "rb") as f:
    a = np.frombuffer(f.read(), dtype=np.uint8).reshape(h, w, 3).astype(int)
R, G, B = a[..., 0], a[..., 1], a[..., 2]
accent = (R > 200) & (G > 80) & (G < 190) & (B < 110)
ys, xs = np.nonzero(accent)
print("capture", w, h, "accent px", len(xs))


def box(mask_x0, mask_x1, mask_y0, mask_y1):
    sel = (xs >= mask_x0) & (xs < mask_x1) & (ys >= mask_y0) & (ys < mask_y1)
    if sel.sum() == 0:
        return None
    return (xs[sel].min(), xs[sel].max(), ys[sel].min(), ys[sel].max())


ring = box(830, 1190, 330, 690)          # centre cover 3px accent border
play = box(340, 470, 845, 915)           # accent play disc
eq = box(810, 850, 860, 900)             # 4 eq bars (accent 85%)
prog = box(505, 1000, 898, 910)          # progress fill
for name, b in (("ring", ring), ("play", play), ("eq", eq), ("prog", prog)):
    if b is None:
        print(name, "MISSING")
        continue
    x0, x1, y0, y1 = b
    print(f"{name}: x {x0}..{x1} (w={x1-x0+1}) y {y0}..{y1} (h={y1-y0+1}) cx={(x0+x1)/2:.0f} cy={(y0+y1)/2:.0f}")
hist = {}
for y in range(0, h, 1):
    n = int(accent[y].sum())
    if n:
        hist[y] = n
bands = sorted(hist)
print("accent y-bands:", [(y, hist[y]) for y in bands if y < 330 or 700 < y < 860][:40])

if ring and eq and prog and play:
    ring_cx, ring_cy = (ring[0] + ring[1]) / 2, (ring[2] + ring[3]) / 2
    well_left = eq[0] - 316
    well_left2 = prog[0] - 12
    well_top = prog[2] - 54
    well_cy = (eq[2] + eq[3]) / 2
    play_cx, play_cy = (play[0] + play[1]) / 2, (play[2] + play[3]) / 2
    print("well_left deltas:", eq[0] - 316, prog[0] - 12, "(should agree)")
    print("ring_cx - well_left =", ring_cx - well_left, "(design 510)")
    print("ring_cy - well_cy =", ring_cy - well_cy, "(design 510-878 = -368)")
    print("play_cx - well_left =", play_cx - well_left, "(design 381-500 = -119)")
    print("play_cy - well_cy =", play_cy - well_cy, "(design 0)")
    print("eq_cy - well_top =", (eq[2] + eq[3]) / 2 - well_top, "(design ~34)")
    print("prog_h =", prog[3] - prog[2] + 1, "(design 3)")
    print("ring w/h =", ring[1] - ring[0] + 1, ring[3] - ring[2] + 1, "(design 340 incl 3px border inside)")