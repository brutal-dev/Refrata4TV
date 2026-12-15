<div align="center">

<img src="src/refrata/resources/brand/refrata4tv-symbol.svg" alt="Refrata4TV" width="128" height="108">

# Refrata4TV

**The Refrata player rebuilt for Android TV: D-pad navigation, a 10-foot interface and the VLC
engine — with AV1 hardware decoding and Chromecast as first-class citizens.**

A fork of [Refrata](https://github.com/LucsLabsStudios/refrata) (GPL-3.0, © LucsLabs Studios),
redesigned from the desktop mouse-and-keyboard model into a living-room console model: top-bar
navigation, focus rings instead of hover, overscan-safe margins and targets ≥56 px.

[![License: GPL-3.0](https://img.shields.io/github/license/brutal-dev/Refrata4TV?color=3E91FF)](LICENSE)
[![Fork of: Refrata 2.2.1](https://img.shields.io/badge/fork%20of-Refrata%202.2.1-FF7A2F)](https://github.com/LucsLabsStudios/refrata)
[![Target: Android TV](https://img.shields.io/badge/target-Android%20TV%20%2F%20Google%20TV-555)](docs/android-tv.md)

[Proposal](docs/fork-project-spec.md) · [Port plan](docs/android-tv.md) · [Brand](docs/brand.md) · [Português](README.pt-BR.md)

</div>

![Refrata4TV home on a TV: hero banner, focusable rails and the prism icon in the top bar](design/baseline/dark/02-home.png)

## Status

Refrata4TV is in the **design-and-port phase**. The full TV interface is prototyped in Figma —
23 screens at 1920×1080, dark theme frozen as the single review baseline (the light mode was
removed on 2026-12-14) — the port strategy is decided (PySide6-android over the existing QML/VLC stack) and the first
engineering phase (Android toolchain on an emulator) is queued. Nothing ships to stores yet.

- **Prototype:** 23 screens (02–23) on the Figma page `03 · Telas`; captures and a per-screen
  palette census live in [`design/baseline/dark/`](design/baseline/dark/).
- **Port:** PySide6 6.8.1 + QML (`src/refrata/ui/`), libVLC engine (`src/refrata/engine.py`) and
  semantic theme (`src/refrata/theme.py`) are kept — see [docs/android-tv.md](docs/android-tv.md).
- **Desktop base:** upstream Refrata 2.2.1 stays the reference for engine, codecs and i18n; the fork
  carries its own design system and its own update key.

> Prototype screenshots show the Portuguese (pt-BR) localization; documentation prose is English and
> pt-BR UI literals appear in code spans.

## What it will offer

| Area | What you get |
|---|---|
| **Living-room UI** | Top-bar navigation (Home · Videos · Music · Up next · Streams · History · Settings), D-pad focus ring (accent + scale), rails and grids navigable without a pointer, overscan-safe margins, targets ≥56 px, 10-foot type scale |
| **Screens** | Home with hero + focusable rails · video grid · music rows with now-playing dock · queue · stream entry with TV keyboard · history grouped by day · 7-tab settings · video and music players · buffering state · library search · dialogs · empty states — 23 screens |
| **Playback** | libVLC engine inherited from Refrata: hardware decode, HDR10/HDR10+/HLG with badge, resume where you left off, speed control, chapters, queue |
| **AV1 first** | AV1 as the default codec with the full MediaCodec selector (Auto/AV1/VP9/HEVC/H.264/MPEG-2/VC-1), unavailable codecs shown faint; a codec chip in the player meta line |
| **Chromecast** | Dedicated cast button in the player and a device picker in settings (DIAL/Cast discovery), with direct-stream fallback when no device is around |
| **Network buffering** | Network-streaming presets Auto/Light/Standard/Heavy mapped to libVLC `network-caching` (300/1000/3000 ms) and a dedicated loading state over the video |
| **Subtitles** | OpenSubtitles search, delay, and a configurable background box: color (black/white/carbon/graphite) and size (percent slider) |
| **Library & network** | Folder scanning with thumbnails and durations, streams through yt-dlp, HTTP/HLS/RTSP/RTMP/SMB, playlists M3U/PLS/XSPF |
| **Audio** | Output device selection, normalization, equalizer and passthrough inherited from the desktop engine |
| **Themes** | Dark only (frozen baseline); the warm light theme was removed on 2026-12-14; semantic tokens only, contrast audited node by node against WCAG AA+ |
| **Updates** | In-app updater with the fork's **own Ed25519 key** — the upstream key is never reused |

## The new icon

The fork's mark keeps the Refrata prism — light entering, refracting into a warm spectrum — and puts
it inside a **minimal LED TV**: rounded body with a thin bezel, central foot, the play-prism in
Brasa `#FF7A2F` with a soft Brasa glow, and the refracted beam exiting Brasa→amber to the right.
Master vector in
[`src/refrata/resources/brand/refrata4tv-symbol.svg`](src/refrata/resources/brand/refrata4tv-symbol.svg)
(variants 256/96/48 rasterized from it). It lives in every top bar and identity slot, is never
recolored; Brasa persists as the single brand accent. Rules in [docs/brand.md](docs/brand.md).

## Prototype gallery

<table>
  <tr>
    <td><img src="design/baseline/dark/04-videos.png" alt="Video grid with D-pad focus ring"></td>
    <td><img src="design/baseline/dark/12-legendas.png" alt="Subtitle settings with background box color and size"></td>
  </tr>
  <tr>
    <td><img src="design/baseline/dark/16-player-video.png" alt="Video player glass controls with HDR badge"></td>
    <td><img src="design/baseline/dark/21-player-buffering.png" alt="Buffering state over the video"></td>
  </tr>
</table>

## Roadmap

| Phase | Scope | Done when |
|---|---|---|
| 0 · Skeleton | `packaging/android/` (gradle + TV manifest + activity shell) | project opens in Android Studio; leanback declared |
| 0.1 · Toolchain | Qt for Android or python-for-android: PySide6 + QML on an ARM emulator | `Main.qml` renders in the emulator |
| 1 · TV navigation | D-pad focus, horizontal rails, ≥56 px targets, 10-foot scale | screens 02–08 navigable by remote |
| 2 · Media | libVLC Android, HW decode, AV1 default, Chromecast in player | screens 10–12 and 16–18 functional |
| 3 · TV settings | ports of screens 09–15 (tabs + cards), updater with the fork key | screens 09–15 functional |

## Project structure

```
Refrata4TV/
├── src/refrata/          Upstream application package (QML UI, VLC engine, semantic theme)
│   └── resources/brand/  Brand assets, incl. refrata4tv-symbol.svg (fork icon master)
├── design/               Figma prototype baselines (dark captures + census)
├── docs/                 Fork proposal, port plan, brand and upstream development guides
├── native/               Rust/C++ module inherited from upstream (frames, RTX, HDR10+)
├── packaging/            Installers and (future) Android package
├── site/                 Upstream site assets
└── tests/                Upstream test suites
```

## Documentation

| Guide | Contents |
|---|---|
| [Fork proposal](docs/fork-project-spec.md) | Design system, screen inventory, navigation model, fork icon, AV1/Chromecast priorities, decisions log |
| [Android TV port](docs/android-tv.md) | Strategy, phases, prototype→code mapping, TV features |
| [Brand](docs/brand.md) | Prism concept, Refrata4TV icon, palette and asset rules |
| [Development guide](docs/development.md) | Running from source, tests, packaging (upstream) |
| [Architecture](docs/architecture.md) | Modules and the video path (upstream) |

## Attribution and license

Refrata4TV is a free fork under [GNU GPL 3.0](LICENSE) of Refrata © LucsLabs Studios; changes are
marked and the prism mark is never recolored. "VLC" is a trademark of VideoLAN — this project is
independent and not affiliated with VideoLAN. The fork ships its own Ed25519 update key; the
upstream key is never reused. Desktop downloads and the release history live upstream. The Android
TV fork and its adaptation are developed by [@brutal-dev](https://github.com/brutal-dev).