# Roadmap: performance, Rust and other platforms

November 2026 audit (versions 1.4.3 and 1.4.4). Where Refrata spends time, what was fixed, what Rust
really gains (measured) and the path to Linux and macOS.

## 1. Where the time goes

| Stage | Who does it | Cost |
|---|---|---|
| Decode video | libVLC (C), on the GPU since 1.4.4 | the largest, already native |
| Get the frame to the screen | libVLC writes straight into a `QVideoFrame`'s memory (I420 or NV12); Qt converts to RGB on the GPU | 1 copy |
| Signal that the frame arrived | 3 Python calls per frame on the video thread + 1 on the UI thread | small, but goes through the GIL |
| Interface | Qt Quick (C++), drawn on the GPU | native |
| Open the app | ~0.5 s importing Python, ~1.6 s assembling the QML | the QML is C++ |
| Library | `os.scandir` (C), thumbnails via libVLC | only on refresh |

## 2. What was fixed

Performance
- **Hardware decoding (1.4.4).** It never worked: libVLC 3 turns the GPU off when the app receives
  frames by callbacks (forces `avcodec-hw=none` in the player). A per-media option
  (`:avcodec-hw=any`) beats that. 4K60 H.264: **1.14 → 0.36 cores (−68%)**, 60 fps, no stalls.
  Limit: on this path libVLC 3 does not draw subtitles over GPU-decoded frames. An item with
  subtitles on (chosen, added, or turned on by the file itself) is reopened in software at the same
  point (`Engine._to_software`); the robustness battery checks the subtitle on screen by comparing
  with the same segment without it.
- **No pointless conversion (1.4.4).** The software decoder delivers I420, and we asked for NV12,
  so libVLC converted every frame on the CPU (~750 MB/s at 4K60). Now we accept its format:
  **−15% CPU** without the GPU.
- **GIL (1.4.4).** Python switch interval at 1 ms (was 5): with another busy Python thread, 4K60
  goes from **~3 to ~20 frames per second** delivered; under no load, nothing changes.
- **Idle (1.4.3).** The app polled libVLC 8×/s forever; now only while playing. Idle CPU: 11.5 →
  1.6 ms/s.
- **Keyboard (1.4.3).** The Space-preview hook only exists with Explorer or the desktop in front.
- **Startup (1.4.3).** Splash screen in ~0.2 s after the click.

Security (1.4.3)
- Playlists cannot point to network folders of another server (it leaked the NTLM password hash).
- Updater only over HTTPS from GitHub; subtitles only HTTPS and up to 8 MB; inter-instance messages
  up to 4 MB.

Stability (1.4.4)
- Volume and mute go through a single point and only reach libVLC when audio is stable: the rare
  crash on close came from `audio_set_mute` in the middle of a track switch.
- "Disabled" on the audio track mutes without shutting the stream down: on links with separate
  audio (YouTube), shutting the stream zeroed the clock and audio only came back after a seek.
- PiP: the small window stops belonging to the main one (Windows hides "child" windows when the
  owner minimizes).
- Second open: waits for the main instance's confirmation for up to 5 s (on Linux, and on slow PCs,
  it opened a second full app).

Updates
- Done: each release carries the installer's Ed25519 signature (name, SHA-256 and version), checked
  by the app (`refrata/ed25519.py`, `updater.py`); a compromised GitHub account alone is not enough
  to push an update.
- Pending: code signing (SignPath, [code-signing.md](code-signing.md)) to remove the SmartScreen
  warning.

### Startup and single instance (1.4.5)

- **Delivery before Qt** (`refrata/fastlaunch.py`): a second `Refrata.exe` tries to hand the files
  to the already-open one over a named pipe (Windows) or a Unix socket, with only the standard
  library, before importing Qt. Takes ~0.2 s.
- **One instance per user** (`refrata/single.py`): a `QLockFile` picks the primary; the local server
  listens before the interface is assembled and holds requests until `release()`. Each request
  carries an id, so resends do not open the file twice.
- **Pre-open**: `build(preopen=...)` hands the file to libVLC before loading the QML; the video is
  ready together with the window.
- **Lazy pages**: only the visible page loads at startup; the others load in the background 1.5 s
  later.
- **Preview (Space)**: Explorer's `Shell.Application` object is cached and warmed after startup
  (~125 → ~23 ms per press).
- **Timeline**: `REFRATA_TRACE=1` prints each startup stage (`refrata/trace.py`).
- **Rare hang**: the font warning (`qt.text.font.db`) came from the render thread and went through
  the Python message handler, which needs the GIL; if the UI thread was waiting on rendering with
  the GIL held, both stopped. The category is now silenced in Qt itself.

## 3. Rust: what was measured

`native/` is a Rust module (PyO3 + maturin) with each frame's callbacks (lock/unlock/display) and a
frame pool. It compiles on Windows without Visual Studio (toolchain
`stable-x86_64-pc-windows-gnu`) and is used with `REFRATA_NATIVE=1`. Result, 4K60, 3 rounds:

| | Python (default) | Rust (`native/`) |
|---|---|---|
| Under no load | 60 fps, p99 between frames 19 ms | 60 fps, p99 24 ms |
| Another busy Python thread | 5 fps | 1–3 fps |

Taking Python out of the video thread alone did **not** win: the UI thread still needs Python to
hand each frame to Qt, and the bottleneck moved. That is why it stays off by default. The real gain
requires the frame to go from Rust straight to the `QVideoSink`, without Python, and that is step 3
below.

What Rust would gain overall: ~0.5 s startup, ~60–100 MB memory, frames without the GIL, end of
PyInstaller. What it would not gain: decoding and drawing are already C/C++; the package still
carries Qt and VLC.

## 4. The Rust path

1. **Always measure**: `tools/perf.py` (CPU, memory, frames) and the `native/` batteries (section 6).
2. **Done**: Rust module in the current app and the build structure (maturin, GNU toolchain without
   Visual Studio).
3. **Rust core with the same QML (cxx-qt)**: the ~4 thousand lines of QML stay; the ~6 thousand of
   Python become Rust, starting with the engine (the frame goes from libVLC to the `QVideoSink`
   without passing through Python). Done criterion: the current e2e and robustness batteries.
4. **VLC 4** when stable: the frame leaves already on the GPU
   (`libvlc_video_set_output_callbacks`).

## 5. Linux and macOS

Linux, status at 1.4.4:
- **e2e battery: 50/50 on Ubuntu 24.04** (WSL, Xvfb, system libVLC 3.0.20). GitHub Actions runs the
  same battery on every push (`.github/workflows/linux.yml`).
- Done: MPRIS2 (media keys, GNOME/KDE media widget, playerctl), "show in folder" from the file
  manager, start with the system (`~/.config/autostart`), default player (`.desktop` + `xdg-mime`),
  texts without "Windows", embedded Fluent icons, Explorer preview hidden.
- Missing: package (Flatpak recommended; AppImage as alternative).

| Part | Windows | Linux | macOS |
|---|---|---|---|
| Engine | embedded libVLC | system/Flatpak libVLC | libVLC from VLC.app |
| Media keys | SMTC (winrt) | MPRIS2 (done) | MPNowPlayingInfoCenter |
| Start with system | `Run` registry | `~/.config/autostart` (done) | Login Items |
| Default player | Registry | `.desktop` + `xdg-mime` (done) | `Info.plist` |
| Space preview | Explorer | hidden | Quick Look has its own |
| Updates | installer + SHA-256 | Flatpak/Flathub | Sparkle |
| Package | PyInstaller + Inno + MSIX | Flatpak / AppImage | notarized .app (paid Apple account) |

## 6. Measurements

Packaged app, Windows 11, 24-core CPU, isolated data, empty library.

| | 1.4.2 | 1.4.3 |
|---|---|---|
| Idle (CPU per second) | 11.5 ms | 1.6 ms |
| 4K60 playing | 2.18 cores | 2.08 cores |
| From click to first image | 2–3 s with nothing | 0.16 s (splash screen) |

1.4.4, real frame path, 4K60 H.264, 3 rounds:

| | Cores | fps |
|---|---|---|
| Software, NV12 (as before) | 1.28 | 60 |
| Software, I420 (1.4.4) | 1.09 | 60 |
| GPU via per-media option (1.4.4, default) | 0.36 | 60 |

How to repeat: `python tools/perf.py` (packaged app, temporary data, never the copy in use).