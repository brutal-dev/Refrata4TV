# 01 — Requirements (Refrata4TV)

> **Status:** draft for approval (step 1 of the SDLC pipeline).
> **Sources:** interview rounds 1–3 (2026-12-14), `docs/android-tv.md`, `docs/fork-project-spec.md`,
> `README.md`, upstream Refrata v2.2.1 code (`src/refrata/`). Prototype: 22 locked dark frames
> (Figma page `03 · Telas`, frames 02–23) + `01 · Tokens`; captures in `design/baseline/dark/`.
> **Language:** documentation prose is English; pt-BR UI literals appear in code spans.
> *(2026-12-15 language pass, user decision: the acceptance criteria were written in pt-BR and are
> now translated to English — meaning unchanged; pt-BR UI literals kept in code spans.)*

## 1. Overview

**Problem.** Refrata (GPL-3.0, © LucsLabs Studios) is a desktop media player (video + music, VLC
engine). Its users watch their library on living-room TVs, but the desktop UI is mouse/keyboard
oriented and there is no Android TV build.

**Objective.** Deliver **Refrata4TV**: an Android TV fork of Refrata with D-pad navigation, a
10-foot dark-only interface, the inherited libVLC engine, and **AV1 decoding + Chromecast as
first-class priorities** — while preserving the upstream license, history and credits.

**Platform.** Android TV / Google TV, min API 24 (Android 7.0), target API 34 (Android 14), 1920×1080
reference canvas, ARM (**arm64-v8a** 64-bit primary; **armeabi-v7a** 32-bit for userspace-32 devices
such as the Kinhank G1 class — ADR-0006). Distribution for v1: **sideloading APK** (no store submission).

**Stack (decided).** Option A — PySide6-android over the existing stack: PySide6 6.8.1 + QML
(`src/refrata/ui/`), libVLC engine (`src/refrata/engine.py`), semantic theme (`src/refrata/theme.py`).

## 2. Users

| User | Context |
|---|---|
| Viewer/listener on a TV | Living room, 10-foot distance, D-pad remote only; wants their Refrata library (videos, music, streams, history) playable on the big screen |
| Sideload enthusiast | Installs APKs manually (USB/adb); accepts GitHub Releases as update source; expects GPL fork credits |
| Fork maintainer (you) | Ships releases, keeps upstream attribution, evolves the fork on branch `main` (the TV-only tree; A2, revised 2026-12-15) |

## 3. Scope

**v1 = plan phases 0, 0.1, 1 and 2** (`docs/android-tv.md`): Android skeleton + toolchain, TV
navigation (frames 02–08), playback (frames 10–12, 16–18) and states/dialogs (frames 19–21).

| In v1 | Out of v1 |
|---|---|
| Top-bar TV navigation, D-pad focus model, 10-foot UI (frames 02–08) | Full settings tabs 09, 13–15 and search 22–23 — **important, non-blocking** (phase 3) |
| Video/music players, transport, panels (frames 16–18) | Auto-updater with the fork key — **deferred to after v1** (decision 2026-12-14); the Updates card becomes a releases link/placeholder |
| AV1 default + MediaCodec selector, HW decode | Light theme — removed from the project (2026-12-14); dark-only |
| Chromecast (cast button, device picker, DIAL discovery) | AI subtitles (Whisper) — out of TV scope (TV SoC cannot run it) |
| Network buffering presets + buffering state (frames 10, 21) | PiP / Explorer / desktop integrations (QuickPlayer, tray, MPRIS, Windows media keys) |
| Subtitles: OpenSubtitles search + appearance (box color/size) | Desktop packaging (`site/`, Windows installer/MSIX, upstream workflows) — removed from the TV branch |
| Dialogs, empty/error states (frames 19–20) | Adaptive cache on stall, stream hint on the Streams screen (v2 per `docs/android-tv.md`) |
| Library ingestion (file picker + monitored folders) and search as non-blocking | Chromecast **receiver app** (full Cast SDK path) — DIAL sender path first |

Priorities: **Must** · **Should** · **Could**.

## 4. Functional requirements

### Platform & distribution

**RF-01 — Install & launch (Must).** The app installs from a sideloaded APK on Android TV (API ≥ 24),
declares the leanback launcher category and appears in the TV app list/row.
- *Given* a v1 APK installed on an Android TV (API ≥ 24) · *When* the user opens Refrata4TV
  from the launcher · *Then* the app opens on Home with the first focusable target visible, within
  the RNF-01 time.

**RF-02 — Dark-only UI (Must).** The app renders exclusively with the frozen dark palette; no
theme switch exists anywhere in the UI (the `Tema` row was removed from Settings › General,
decision (l); the light theme was removed from the project, decision k).
- *Given* any app screen · *When* the user looks for theme/appearance options · *Then* no theme
  selector exists and the UI stays on the frozen dark theme (baseline `design/baseline/dark/`).

### Navigation & TV UI (phase 1 — frames 02–08)

**RF-03 — Top-bar navigation (Must).** Top bar with tabs Home · Videos · Music · Up next · History ·
Streams · Settings plus a search icon on the right; the active tab shows its indicator; Back on the
first tab leaves the app.
- *Given* the app open · *When* the user navigates with the left/right arrows on the top bar ·
  *Then* focus moves between tabs, the active tab is visually indicated and the corresponding
  content opens with OK.

**RF-04 — D-pad & media keys (Must).** Full remote control: arrows navigate, OK opens/plays, Back
goes back/exits, Menu opens context actions; remote media keys (play/pause, seek forward/back)
control playback.
- *Given* a device with a TV remote · *When* the user uses the arrows/OK/Back/Menu or the media
  keys · *Then* each key produces exactly the mapped behavior (navigation, open, back, context,
  play/pause, seek), with no mouse or physical keyboard dependency.

**RF-05 — Focus model (Must).** Every screen entry shows an initial visible focus; focus = 3px
accent ring + scale 1.03; no action is available only on hover; all interactive targets are
≥56×56 px (transparent hit areas allowed); overscan-safe margins (~5% of each edge).
- *Given* any screen 02–08 · *When* the screen is shown · *Then* there is a visible focusable
  target without prior interaction, and every interactive target occupies ≥56×56 px inside the
  safe area.

**RF-06 — Home (Must).** Hero banner "Continue watching" with accent progress + focusable
horizontal rails (Recently played, Recently added, To listen); OK on the hero resumes the last item
from its saved position.
- *Given* a library with played items · *When* the user opens Home and presses OK on the hero ·
  *Then* the media resumes from the saved position (history `pos`) in the video player.

**RF-07 — Videos (Must).** 16:9 card grid with D-pad focus, a sorting control and play-on-OK.
- *Given* videos in the library · *When* the user navigates to the Videos grid and presses OK on a
  card · *Then* the video opens full-screen in the player; the sorting can be changed with the
  sorting control without leaving the screen.

**RF-08 — Music (Must).** Square cover rows + "Now listening" band; playback continues in the
background via MediaSession when leaving the screen; Back returns to the list with the music
playing.
- *Given* music in the library · *When* the user starts a song and navigates to another screen ·
  *Then* playback continues in the background (MediaSession active) and going back to the Music
  screen shows the current track.

**RF-09 — Up next / queue (Must).** Vertical list with the current item highlighted (accent-soft
background + equalizer bars), per-row actions via context menu (Menu/long OK), shuffle/repeat/clear.
- *Given* a playback queue · *When* the user opens `A seguir` (Up next) · *Then* the current item
  is highlighted, every row exposes actions via a context menu, and shuffle/repeat/clear work by
  D-pad.

**RF-10 — Streams (Must).** URL entry via on-screen keyboard (D-pad), recent streams list,
play-on-OK; supported inputs: HTTP/HLS/RTSP/RTMP/SMB (engine) and yt-dlp site resolution.
- *Given* the user on Streams · *When* they type/paste a URL with the on-screen keyboard and
  confirm · *Then* the stream plays in the player and the URL enters the recents list; streams from
  yt-dlp-supported sites are resolved and played.

**RF-11 — History (Must).** List grouped by day showing the stop position ("Stopped at …"),
play-on-OK resumes; "Clear all" is destructive and requires double confirmation via a focused
dialog (frame 19).
- *Given* history with items · *When* the user presses OK on an entry · *Then* the media resumes
  from the recorded position; and *when* they trigger `Limpar histórico` (Clear history) · *then*
  the clear only happens after the second confirmation in the focused dialog.

### Playback (phase 2 — frames 10–12, 16–18)

**RF-12 — Video player overlay (Must).** Glass overlay over the video: focusable seek bar,
transport cluster (−10 s / play / +10 s, 72/96/72), title, HDR badge and codec chip; controls
appear on any D-pad key and hide after ~4 s without interaction.
- *Given* a video playing · *When* the user presses any D-pad key · *Then* the controls appear over
  the video (glass) and hide after ~4 s of inactivity; the seek bar is focusable and the codec/HDR
  chip reflects the playing content.

**RF-13 — Player panels (Must).** Menu opens focusable panels: tracks, subtitles, speed
(0.25–3× slider), audio and EQ.
- *Given* the video player active · *When* the user presses Menu · *Then* the panels (tracks,
  subtitles, speed 0.25–3×, audio, EQ) open as focusable pages and the changes apply to the
  current playback.

**RF-14 — Codec policy (Must).** AV1 is the default decode preference; the selector offers
Auto | AV1 | VP9 | HEVC | H.264 | MPEG-2 | VC-1; availability comes from the device
`MediaCodecList` and unavailable codecs render faint/disabled (never silently).
- *Given* the `Decodificação & Chromecast` (Decoding & Chromecast) card · *When* the device has no
  decoder for a codec · *Then* the option appears disabled/faint with the caption `Cinza =
  indisponível neste dispositivo` (grey = unavailable on this device) and cannot be selected; AV1
  comes selected by default when available.

**RF-15 — Hardware decode (Must).** libVLC on Android decodes with hardware acceleration
(`avcodec-hw` with AV1 preference); 1080p plays HW-decoded when the device supports the codec
(RNF-03); a CPU-only fallback is announced, not silent.
- *Given* a 1080p video with a codec the device supports in HW · *When* playback starts · *Then*
  decoding is by hardware; and *when* only a CPU fallback exists · *then* the app informs that it
  is decoding in software.

**RF-16 — Chromecast (Must).** Dedicated cast button on the player action row; device picker on the
`Decodificação & Chromecast` settings card; discovery via DIAL on the local network.
- *Given* a Cast/Chromecast device on the same network · *When* the user triggers the cast button in
  the player · *Then* the device is discovered via DIAL and the stream is sent to the chosen
  device; with no device discovered, the cast does not start and the app informs (direct fallback =
  RF-27).

**RF-17 — Network buffering (Must).** Segmented Auto | `Leve` (300 ms) | `Padrão` (1000 ms) |
`Pesado` (3000 ms) mapped to libVLC `:network-caching` (Auto = omitted/VLC default); applied when
media opens; persisted in settings (`streaming/network-caching`).
- *Given* the `Reprodução` (Playback) card · *When* the user chooses a `Streaming de rede` (Network
  streaming) preset and opens a network stream · *Then* the applied network cache is the preset's
  (300/1000/3000 ms; Auto = VLC default) and the choice persists across sessions.

**RF-18 — Buffering state (Must).** Frame 21 state: glass scrim 0.70 over the video, controls
hidden, accent spinner + `Carregando…` ("Loading…"), D-pad stays active.
- *Given* a network stream loading · *When* the buffer is not ready · *Then* the buffering state
  appears per frame 21 (scrim + spinner + `Carregando…`) and the D-pad stays responsive; once
  loaded, the controls return to normal.

**RF-19 — Subtitles (Must).** OpenSubtitles search (explicit user action), delay and
font/language settings; appearance: size, text color, background box (None/Box/Half), box color
(black/white/carbon/graphite swatches) and box size (percent slider); persisted
(`subtitles/background-color`, `subtitles/background-size`).
- *Given* a video with subtitles · *When* the user searches subtitles (OpenSubtitles) and adjusts
  the appearance in the `Legendas` (Subtitles) card · *Then* the search only fires on an explicit
  user action, the background box applies the chosen color/size, and the preferences persist.

**RF-20 — Music stage (Must).** Frame 18: cover carousel + glass dock over a blurred background;
transport and queue actions reachable by D-pad.
- *Given* a music track playing · *When* the user opens the music stage · *Then* the cover spins in
  a carousel over a blurred background with a glass dock, and transport/queue operate by D-pad.

**RF-21 — Media ingestion & library (Must).** Media is added via the system file picker
(`ACTION_VIEW`/`OPEN_DOCUMENT`) and monitored folders; the library scans and indexes videos/music
with thumbnails and durations (inherited `library.py` behavior), adapted to Android storage.
- *Given* media in storage accessible to the app · *When* the user adds a monitored folder or opens
  a file with the system picker · *Then* indexing occurs (thumbs + durations) and the items appear
  on the corresponding screens (Videos/Music/Home).

### States & dialogs (frames 19–21)

**RF-22 — Destructive confirmation (Must).** Destructive actions (clear history, clear all,
remove) require a focused dialog with double confirmation (frame 19); card context menus are
focusable.
- *Given* a destructive action available · *When* the user triggers it · *Then* a focused dialog
  requires confirmation in two steps before executing; canceling keeps the state intact.

**RF-23 — Empty & error states (Must).** Frame 20 states: empty library, missing file, failed
stream — each with a recovery CTA; a failed stream offers retry.
- *Given* an empty library, a missing file or a failed stream · *When* the user reaches the state ·
  *Then* the screen corresponding to frame 20 is shown with a recovery CTA (e.g., add media/retry)
  and the app does not crash.

### Settings & search (phase 3 — important, non-blocking)

**RF-24 — Full settings (Should).** Settings tabs Geral · Reprodução · Som · Legendas · Biblioteca ·
Sistema · Sobre (frames 09, 13–15) with cards exactly as designed: playback controls, sound/EQ,
subtitle appearance, monitored folders + metadata/cache, system/logs/storage, and the About card
with fork identity and credits.
- *Given* the user in Settings · *When* they navigate the 7 tabs · *Then* each tab shows the cards
  of the corresponding frame (09–15) functional by D-pad, with preference persistence.

**RF-25 — Library search (Should).** Frames 22–23: search field + results grouped by type
(Vídeos/Músicas/Histórico) with counts, first row focused; no-results state with recovery hint
(Settings › Library); Back clears and closes.
- *Given* the search open · *When* the user types a term · *Then* the results grouped by type
  appear with counts and the first row focused; and *when* there are no results · *then* the frame
  23 state appears with a recovery hint.

**RF-26 — Auto-updater (Could — post-v1).** In-app updater with the fork's **own Ed25519 key** via
GitHub Releases (frame 15 "Updates" card). Deferred past v1 (decision 2026-12-14); in v1 the card
is a releases link/placeholder.
- *Given* a release published on the fork's GitHub · *When* the updater (post-v1) checks · *Then*
  the package is validated by SHA-256 + Ed25519 with the fork's key (never the upstream key) before
  installing; *in v1*, the "Updates" screen only points to the releases.

**RF-27 — Cast direct-stream fallback (Should).** When no Chromecast device is discovered, the
player can fall back to direct streaming instead of blocking the cast action.
- *Given* no Cast device discovered · *When* the user tries to send to the Chromecast · *Then* the
  app informs and can continue with direct local playback (without a device).

## 5. Non-functional requirements

| ID | Requirement | Measurable value |
|---|---|---|
| RNF-01 | Cold start | Launcher → first focusable frame ≤ **3 s** on the reference mid-range setup (AVD Android TV API 34 1080p + one physical device), measured from launch intent |
| RNF-02 | Focus latency | D-pad focus change renders within **≤16 ms** (one 60 Hz frame); no dropped key during normal navigation |
| RNF-03 | Playback performance | **1080p** video with hardware decode when the device supports the codec; AV1 default when available; CPU fallback always announced |
| RNF-04 | 10-foot readability | Minimum UI type ≈ **24 px equivalent** at 1920×1080; overscan-safe margin ≥ **5%** per edge |
| RNF-05 | Target size | Every interactive target ≥ **56×56 px** (transparent hit areas allowed) |
| RNF-06 | Contrast (WCAG AA+) | Text ≥ **4.5:1**, UI components ≥ **3:1** vs effective background, per the frozen baseline; registered exceptions (on-accent 2.60:1, text-faint 3.31–3.63:1) stay flagged pending approval — never silently changed |
| RNF-07 | Platform | min API **24**, target API **34**, ARM (**arm64-v8a** + **armeabi-v7a**), leanback launcher + media keys declared |
| RNF-08 | Theme | **1** theme (dark); zero light-mode assets or code paths on the TV branch |
| RNF-09 | Localization | All **14** upstream languages selectable; QA gate: no overflow/truncation at 10-foot scale on frames 02–23 in any language |
| RNF-10 | Privacy & security | **0** telemetry/analytics calls; network egress only to user-initiated third parties; **0** secrets (OMDb key, Ed25519 key, signing key) in repo or docs |
| RNF-11 | Robustness | Unsupported codec / failed stream / missing file never crash; error state with recovery renders; **0** ANR/crash in QA sessions |
| RNF-12 | Audio continuity | Music keeps playing when leaving the Music screen (MediaSession); remote media keys work system-wide |

## 6. Business rules

| ID | Rule |
|---|---|
| RN-01 | GPL-3.0 is preserved: LICENSE and notices stay, changes are marked, attribution to LucsLabs Studios is visible (README + About card). |
| RN-02 | Brand: the prism is never recolored; "LucsLabs Studios" always beside it; the fork icon lives only in top bars and identity slots — never over players (frames 16–18, 21). |
| RN-03 | "VLC" is a VideoLAN trademark; the app and materials state the project is independent and not affiliated with VideoLAN. |
| RN-04 | The dark baseline (`design/baseline/dark/`) is **view-only**: any design change needs explicit per-item user approval and a log entry in the baseline README. |
| RN-05 | Update key policy: the fork ships its **own** Ed25519 key; the upstream key is never reused; the private key never enters the repo. |
| RN-06 | Destructive actions require double confirmation (clear history, clear all, remove). |
| RN-07 | v1 distribution is sideloading APK only; no store submission in v1. |
| RN-08 | Codec availability is device-driven (`MediaCodecList`); unavailable options render faint/disabled, never silently. |

## 7. Personal data (LGPD)

| Data | Purpose | Where it lives | Leaves the device? |
|---|---|---|---|
| Local media paths/filenames, thumbnails | Library indexing & display | App-private storage | No |
| Watch history + resume positions (`history.db`, SQLite) | History page, resume, "continue watching" | App-private storage | No |
| Stream URL history | Recent streams list | App-private storage | No |
| Settings/preferences (buffering, subtitles, language, accent…) | App behavior | App-private storage | No |
| Subtitle search queries | OpenSubtitles search | Transient | **Only** on explicit user search action |
| Metadata/cover queries | Online covers & metadata | Transient | **Only** when the user enables/triggers the fetch (OMDb) |
| Resolved site streams | yt-dlp streams | Transient | **Only** when the user plays a site stream |
| LAN discovery | Chromecast/DIAL device list | Transient | LAN only, never internet |

- **No telemetry, no analytics, no crash reporting** (decision, interview round 2).
- User controls: clear history (double confirmation, RF-11), clear cache (Sistema tab, RF-24),
  remove monitored folders (RF-24).
- Service credentials (OMDb API key, fork Ed25519 key, APK signing key) are not personal data and
  are managed per RNF-10/RN-05 — never committed.

## 8. Assumptions & constraints

- **A1.** Base codebase: Refrata v2.2.1 (GPL-3.0, © LucsLabs Studios); strategy option A
  (PySide6-android) per `docs/android-tv.md`.
- **A2.** *(revised 2026-12-15, user decision)* `main` is the working branch and holds **only** the
  Android TV version: `android-tv-app` was fast-forwarded into `main` and `tv-android`/
  `android-tv-app` were deleted (local + remote). Removing the remaining desktop-only content
  (modules/QML/keys) is tracked as the S0.1/S1 cleanup slice — `docs/04-backend.md` §5.4.
  Original text: working branch `android-tv-app` (TV-only subset); `main`/`tv-android` keep the
  full tree untouched.
- **A3.** Visual ground truth: 22 locked dark frames + `design/baseline/dark/` captures (census
  v13); dark-only; changes follow RN-04.
- **A4.** No fixed release date; each phase has a "done when" gate (`docs/android-tv.md`).
- **A5.** QA devices: Android TV emulator (AVD 1080p) + one physical TV/box (interview round 3).
- **A6.** Known risk: PySide6 Android wheels are not officially published — phase 0.1 must resolve
  the toolchain (Qt for Android build or python-for-android recipe) before phase 1.
- **A7.** Out of TV scope by decision: AI subtitles (Whisper), PiP/Explorer/desktop integrations.
- **A8.** Upstream desktop docs (`development.md`, `code-signing.md`, `microsoft-store.md`) remain
  reference material for the fork but desktop packaging is not part of the TV branch deliverables.

## 9. Open questions

None of these blocks a Must item:

- **OQ-01.** Which physical device is the QA reference (model affects RNF-01/03 measurement setup,
  not requirement content).
- **OQ-02.** OMDb API key provisioning/quota — needed before the library metadata feature; secret
  handling is a step 7/8 (security/devops) concern.
- **OQ-03.** Chromecast direct-stream fallback (RF-27, Should) in v1 or post-v1 — default: in v1 if
  phase 2 has slack.

## 10. Approval

- [x] Approved by the user (date: 2026-12-14).
- [x] Language pass (2026-12-15, user decision): documentation is English-only (pt-BR UI literals
  in code spans); acceptance criteria translated from pt-BR without changing meaning.
- Exit criteria check: every RF has ID + priority + ≥1 acceptance criterion ✔; every RNF is
  measurable ✔; no open question affects a Must item ✔; user approval ✔ (2026-12-14).
