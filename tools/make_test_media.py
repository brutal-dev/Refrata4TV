"""Generate demo media for the TV shell harness (`python -m refrata.tvshell`).

The TV shell reads playable files from `$REFRATA_DATA/demo`; this writes a few into that
directory (default: the harness's isolated dir) so playback can be exercised on a machine
with no media library:

  tone.wav      8 s stereo tone (stdlib `wave`)
  pattern.gif   moving-box animation (Pillow; libVLC plays GIF via its ffmpeg demuxer)

Dev tool: not imported by the app, not part of the release. Needs nothing beyond the
existing venv (Pillow). Real video files from S2's library replace this demo media.

    python tools/make_test_media.py [dir]
"""
from __future__ import annotations

import math
import os
import sys
import tempfile
import wave

W, H = 640, 360
FPS = 24
SECONDS = 8


def make_wav(path: str) -> None:
    rate = 44100
    n = rate * SECONDS
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(rate)
        frames = bytearray()
        for i in range(n):
            t = i / rate
            f = 440.0 if (t // 1) % 2 == 0 else 554.0
            v = int(12000 * math.sin(2 * math.pi * f * t))
            frames += v.to_bytes(2, "little", signed=True) * 2
        w.writeframes(bytes(frames))


def make_gif(path: str) -> None:
    from PIL import Image, ImageDraw
    frames = []
    for i in range(FPS * SECONDS // 2):   # 12 fps gif
        img = Image.new("RGB", (W, H), (18, 20, 26))
        d = ImageDraw.Draw(img)
        x = int((W - 120) * i / (FPS * SECONDS // 2 - 1))
        d.rounded_rectangle([x, H // 2 - 60, x + 120, H // 2 + 60], 16, fill=(255, 106, 61))
        d.rectangle([0, H - 24, W * i // (FPS * SECONDS // 2), H], fill=(255, 106, 61))
        d.text((16, 16), f"Refrata4TV demo {i}", fill=(230, 233, 240))
        frames.append(img)
    frames[0].save(path, save_all=True, append_images=frames[1:], duration=83, loop=0)


def main() -> int:
    target = sys.argv[1] if len(sys.argv) > 1 else os.path.join(tempfile.gettempdir(), "refrata4tv-tv-shell", "demo")
    os.makedirs(target, exist_ok=True)
    made = []
    wav = os.path.join(target, "tone.wav")
    make_wav(wav)
    made.append(wav)
    gif = os.path.join(target, "pattern.gif")
    make_gif(gif)
    made.append(gif)
    for p in made:
        print(p, os.path.getsize(p))
    return 0


if __name__ == "__main__":
    sys.exit(main())