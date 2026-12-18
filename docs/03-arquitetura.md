# 03 — Architecture (Refrata4TV)

> **Status:** draft for approval (step 3 of the SDLC pipeline).
> **Read before:** `docs/01-requisitos.md` (approved). The UX/design layer was delivered by another
> agent and is **not** re-derived here: authoritative sources are the Figma prototype (page `03 ·
> Telas`, 22 locked dark frames), `design/baseline/dark/` (baseline v13), `docs/fork-project-spec.md`,
> `docs/brand.md`, `docs/android-tv.md`. Dark baseline stays **view-only** (RN-04).
> **Language:** documentation prose is English; pt-BR UI literals appear in code spans.

## 1. Platform & stack

Refrata4TV is a **port of the desktop Refrata app to Android TV**, keeping the existing stack
(decision **option A**, `docs/android-tv.md`): PySide6 + QML UI, libVLC engine, semantic theme.
The simplest architecture that meets the RNFs — **no** microservices, queues or extra cache,
because the app is a single local player with no backend of its own.

### 1.1 Fixed stack & versions

| Component | Version | Source of truth | Verification |
|---|---|---|---|
| Python | ≥ 3.12 | `pyproject.toml` (`requires-python`) | pinned in repo |
| PySide6 (Qt for Python) | 6.8.1 | `requirements.txt` | pinned; **Android wheel not officially published** (risk R-1) |
| python-vlc | 3.0.21203 | `requirements.txt` | pinned |
| libVLC (media runtime) | 3.x | wrapped by python-vlc | desktop pinned; **Android build "not verified" — phase 0.1/2** |
| yt-dlp | 2026.12.6 | `requirements.txt` | pinned (kept current; sites change) |
| Pillow | 13.0.0 | `requirements.txt` | pinned; bumped from 12.2.0 by the security review (2026-12-14, SEC-01: 67 known vulnerabilities in 12.2.0, all fixed ≤ 13.0.0; `docs/07-seguranca.md`) |
| Qt for Android / python-for-android toolchain | — | `docs/android-tv.md` phase 0.1 | **"not verified" — resolved in phase 0.1** |
| Android min / target API | 24 / 34 | `docs/01-requisitos.md` RNF-07 | decided |
| CPU architecture | ARM (arm64-v8a primary; armeabi-v7a 32-bit — ADR-0006, spike-gated) | RNF-07 | decided |

> Desktop-only deps are **not** carried to the TV branch: `jeepney` (Linux MPRIS), `winrt-*`
> (Windows media keys), per `requirements.txt` environment markers.

### 1.2 Alternatives considered (and why not)

| Alternative | Why rejected for v1 |
|---|---|
| **Native Kotlin + AndroidX Media3/ExoPlayer** | Best Android integration (HW decode, Cast, leanback), but a full rewrite of the QML UI, library, history and i18n — abandons the reused design system and the GPL-credited codebase. Highest cost, highest risk. |
| **Flutter / React-Native UI over libVLC** | New UI stack; the 22-frame design system is already expressed in QML + `theme.py` tokens. Rewrite without reuse. |
| **Option A — PySide6-android (chosen)** | Least rewrite: keeps `src/refrata/ui/` (QML), `engine.py` (libVLC), `theme.py`, `library.py`, `history.py`, `i18n.py`. Reuses the mapped design system. Cost: immature Android packaging (R-1) and a video-path re-validation (R-2). |

## 2. Architecture style, modules, layers & dependency direction

A **layered single-process app** (no inbound server). Dependencies point **downward only**; the UI
never calls libVLC directly, and integrations are isolated behind service modules.

```
┌─────────────────────────────────────────────────────────────┐
│ UI layer (QML)  src/refrata/ui/                               │
│   Main · TopBar · HomePage/Shelf · VideosPage · MusicPage/    │
│   MusicStage · QueuePage · NetworkPage · HistoryPage ·        │
│   SettingsPage · PlayerView · dialogs · states                │
│   ← renders theme tokens (theme.py), binds settings/history   │
├─────────────────────────────────────────────────────────────┤
│ App services (Python)                                         │
│   settings.py · history.py · library.py · theme.py · i18n.py  │
│   media.py · tools.py (bookmarks/skip) · playlists.py         │
│   ← own persistence & domain rules; expose QML properties     │
├─────────────────────────────────────────────────────────────┤
│ Engine  engine.py (libVLC)  +  vlcpath.py (libVLC discovery)  │
│   playback · queue · tracks · EQ · picture · Chromecast cast  │
│   ← isolated; talks to libVLC via ctypes; frames → sink       │
├─────────────────────────────────────────────────────────────┤
│ Integrations (isolated, explicit-action only)                 │
│   subsearch.py (OpenSubtitles) · ytdlp.py/websites.py (streams)│
│   updater.py/ed25519.py (post-v1)                             │
├─────────────────────────────────────────────────────────────┤
│ Platform (Android / Qt)  packaging/android/ · activity shell  │
│   storage (SAF) · MediaSession · media keys · leanback        │
└─────────────────────────────────────────────────────────────┘
```

**Dependency rules**
- UI → services → engine/platform. QML binds to service properties/signals; it does not import
  libVLC or open sockets.
- Integrations sit beside the engine and are reached only through service calls triggered by an
  **explicit user action** (LGPD; RN/RNF-10). No integration runs at startup.
- `theme.py` is the single source of design tokens for the UI (no loose hex in QML).
- Platform concerns (storage paths, MediaSession, media keys, leanback intent) are confined to the
  platform layer and the Android activity shell.

### 2.1 Module disposition for the TV branch

| Group | Modules | Decision |
|---|---|---|
| **Keep (core)** | `app`, `__main__`, `engine`, `library`, `media`, `settings`, `history`, `theme`, `i18n`, `colorinfo`, `opening`, `playlists`, `tools`, `subparse`, `subsearch`, `ytdlp`, `websites`, `clips`, `nativelog`, `trace` | reuse; adapt paths/lifecycle |
| **Rework (Android/TV)** | `vlcpath` (bundled libVLC), `settings`/`history` (DATA_DIR → Android app dir), `theme` (**drop light**), `scrub_thumbs` (D-pad scrub, no hover), `shortcuts` (D-pad map), `single`/`fastlaunch`/`launchsplash` (Android lifecycle), `__main__` (activity), all `ui/*.qml` (D-pad/10-foot) | adapt to TV |
| **Remove / out of scope (A7)** | `quicklook` (Explorer), `tray`, `mpris`/`mpris_wire` (Linux), `mediakeys` (Windows SMTC), `aisubs` (Whisper), `assoc` (Windows), `hdroutput`/`hdrdisplay`/`reopen` (Windows HDR scRGB/DXGI), NVIDIA RTX in `native/` | desktop/OS-specific — drop or replace (Android HDR handled separately) |
| **Deferred (post-v1)** | `updater`, `ed25519` | code kept, feature disabled until post-v1 (RF-26, RN-05) |

> A file-by-file map is produced inside the implementation slices (§7), not here.

## 3. Data model

All persistence is **local and app-private** on Android. Two stores carry over from upstream; media
access goes through the Storage Access Framework (SAF).

### 3.1 Stores & entities

| Store | Contents | Key fields | Retention |
|---|---|---|---|
| `settings.json` | preferences (key→value) | `theme` (dark-only on TV), `accent`, `resume`, `hwdec`, `volume`, `folders`, `language`, `streaming/network-caching`, `subtitles/background-color`, `subtitles/background-size`, codec preference, bookmarks, skipMarks | until changed/removed |
| `history.db` (SQLite) | one row per played file/link | see §3.2 | **until the user removes it** (no auto-expiry; upstream rule) |
| library cache | thumbnails + durations (threaded scan) | media path → thumb/duration | rebuildable; clearable (Sistema tab) |
| SAF grants | monitored folders / picked files | URI permissions | per Android model |

**Entities**
- `MediaItem` — path/URI, title, type (video/music), duration, thumbnail, resume position.
- `HistoryEntry` — SQLite row (§3.2): path, title, first/last play, plays count, pos, len, done.
- `Folder` — monitored folder URI (settings `folders`).
- `StreamURL` — network link (history rows with `://`), recent list.
- `Bookmark` / `SkipMark` — marked points / intro-outro (settings `bookmarks`, `skipMarks`).

### 3.2 `history.db` schema (carried over verbatim)

```sql
CREATE TABLE IF NOT EXISTS history (
    path  TEXT PRIMARY KEY,
    title TEXT NOT NULL DEFAULT '',
    first REAL NOT NULL DEFAULT 0,
    last  REAL NOT NULL DEFAULT 0,
    plays INTEGER NOT NULL DEFAULT 0,
    pos   INTEGER NOT NULL DEFAULT 0,
    len   INTEGER NOT NULL DEFAULT 0,
    done  INTEGER NOT NULL DEFAULT 0,
    key   TEXT NOT NULL DEFAULT ''      -- folded title+path for accent-insensitive search
);
CREATE INDEX IF NOT EXISTS history_last ON history(last DESC);
-- PRAGMA journal_mode=WAL; PRAGMA synchronous=NORMAL; PRAGMA user_version=1
```

- **Indexes:** PK `path`; `history_last` on `last DESC` (newest-first paging). Search uses
  `instr(key, ?)` on the folded key (no wildcards to escape).
- **Paging:** `HistoryPageModel` reads PAGE=150 rows lazily (`canFetchMore`/`fetchMore`); day
  grouping computed in SQLite (`date(last,'unixepoch','localtime')`).
- **Resume:** position saved periodically (~30 s) while playing; `pos<10 s` or `pos>len−15 s`
  resets to 0 (no resume at the very start/end).
- **Resilience:** WAL; a damaged file is set aside (`history.broken-<time>.db`) and a new one
  started; unreadable → in-memory only. Writes are one row, well under a millisecond.
- **Personal data:** history is personal data (LGPD §6). Kept locally, never transmitted, user
  removable (clear history = double confirmation, RN-06; clear cache, RF-24).

### 3.3 Android storage mapping

`settings.DATA_DIR` changes from `%LOCALAPPDATA%/Refrata` (desktop) to the **app-private files
dir** on Android. Media is read via **SAF** (`ACTION_OPEN_DOCUMENT`/`ACTION_VIEW`) and monitored
folder URIs; the desktop `folders` default (`~/Videos`, `~/Music`) is replaced by user-granted
URIs. The `REFRATA_DATA` env override is kept for tests.

## 4. Integration contracts (outbound only)

**There is no inbound HTTP API** — Refrata4TV is a local player, not a server. No OpenAPI spec is
produced; the "API contract" here is the set of **outbound** integrations, each isolated and
triggered only by an explicit user action (RNF-10). Authentication uses keys read from the
environment or the git-ignored `refrata/_keys.py` (never committed; RNF-10/RN-05).

| Integration | Module | Endpoint | Trigger | Auth | Errors / notes |
|---|---|---|---|---|---|
| **OpenSubtitles** | `subsearch.py` | `https://api.opensubtitles.com/api/v1` (REST v1) | explicit subtitle search | API key (`REFRATA_OPENSUBTITLES_KEY` / `_keys.py`); **feature hidden without a key** | search by OpenSubtitles hash, then by name; UA `Refrata v<ver>`; 8 MB cap; 15 s timeout; runs on a QThread |
| **yt-dlp streams** | `ytdlp.py`, `websites.py` | site resolvers (YouTube/Vimeo/…); self-update check `https://pypi.org/pypi/yt-dlp/json` | explicit stream play | none | keeps yt-dlp current; site changes are external failures → error state (RF-23) |
| **Chromecast / cast** | `engine.py` | LAN cast renderers, discovered via **mDNS** (libVLC discoverer) | explicit cast action | none | devices in `renderers`; `castingTo` property; HW decode disabled while casting. Design mentions DIAL/Cast — current engine path is libVLC mDNS; reconcile in phase 2 (open decision OQ-A3) |
| **GitHub Releases (updater)** | `updater.py`, `ed25519.py` | `https://api.github.com/repos/<fork>/releases/latest` | **post-v1** (RF-26) | Ed25519 (fork key) + SHA-256 | deferred; in v1 the "Updates" card is a releases link/placeholder |
| **About / external link** | `ui/SettingsPage.qml` | `https://github.com/LucsLabsStudios/refrata` | explicit click | none | opens browser |

**Removed integrations (out of TV scope):** HuggingFace Whisper model download (`aisubs.py`, A7);
MPRIS/D-Bus (Linux); Windows SMTC media keys.

> **Gap G-1 — OMDb / online covers.** `docs/01-requisitos.md` (LGPD, RF-24) and the design
> (frame `13 · Ajustes · Biblioteca`, "online covers") reference an OMDb metadata/cover provider,
> but **no such module exists in the current tree** (grep: no `omdb`/`tmdb`). This is a planned
> integration, not yet built. It belongs to the **important, non-blocking** settings phase (RF-24),
> so it does **not** block any Must item. Decision needed before phase 3: which provider (OMDb vs
> TMDB vs other), key provisioning, and cache/clear behaviour. Tracked as **OQ-A1** (§9).

## 5. Threat model (STRIDE)

**Assets:** watch history & resume positions (personal data); library paths/URIs; API keys
(OpenSubtitles, future OMDb); the fork Ed25519 update key & APK signing key (private); user media.

**Trust boundaries:** app ↔ Android OS (storage/permissions/sandbox); app ↔ internet
(OpenSubtitles, yt-dlp sites, GitHub Releases); app ↔ LAN (cast); user ↔ sideloaded APK; UI ↔ engine.

| STRIDE | Threat | Mitigation |
|---|---|---|
| **S**poofing | Fake cast device on LAN; fake/malicious update | Cast is LAN-only and user-initiated; updates verified by **Ed25519 (fork key) + SHA-256** before install (RN-05) |
| **T**ampering | Tampered sideloaded APK; corrupted `settings.json`/`history.db`; yt-dlp site drift | Sign the APK; validate settings via `_valid`/`_clean`; history damaged-file set-aside; treat resolver failures as recoverable error states (RF-23) |
| **R**epudiation | (low — local app, no transactions) | n/a for v1 |
| **I**nfo disclosure | History/paths leak; API keys leak; third parties see queries | App-private storage; **no telemetry/analytics**; keys only via env/`_keys.py` (git-ignored), never in repo (RNF-10); third-party calls **only on explicit action**; Chromecast LAN-only |
| **D**enial of service | Huge library/history; slow network/cloud drives | In-memory RECENT=300, VISIBLE=40, paged history (150/page); existence checks on a worker thread with `EXISTS_TTL` cache; buffering presets (RF-17) |
| **E**levation of privilege | Over-broad storage access | Android sandbox; minimal permissions; media via SAF user grants (no broad storage permission) |

## 6. Personal data (LGPD) — architecture view

Mirrors `docs/01-requisitos.md` §7. History, resume positions, library URIs and settings live in
**app-private local storage** and never leave the device. Network egress happens **only** for the
explicit-action integrations in §4 (subtitle search query, site-stream resolution, cast on LAN).
**Zero telemetry.** User controls: clear history (double confirmation), clear cache, remove folders.
Service credentials (OpenSubtitles/OMDb key, Ed25519 key, signing key) are not personal data and are
managed per RNF-10/RN-05 — never committed.

## 7. Implementation slices (ordered, tied to RFs)

Each slice is small, ordered, and mapped to the phase gates in `docs/android-tv.md`.

| Slice | Phase | Scope | RFs | Gate ("done when") |
|---|---|---|---|---|
| **S0 · Skeleton** | 0 | `packaging/android/` gradle + TV manifest + leanback + activity shell | RF-01 | project opens in Android Studio; leanback declared |
| **S0.1 · Toolchain** | 0.1 | Qt for Android / p4a: PySide6 + QML on an ARM emulator; resolve R-1, R-2 | RF-01 (enabler) | `Main.qml` renders in the emulator |
| **S0.2 · 32-bit (armv7a)** | 0.1 | armeabi-v7a leg: Qt armv7 prebuilts (aqt) + from-source PySide6/shiboken6 bindings + p4a; **gated by feasibility spike** (ADR-0006) | RF-01 (enabler) | bindings cross-compile for armeabi-v7a (spike go/no-go with evidence) |
| **S1 · TV shell & navigation** | 1 | dark-only `theme.py`; top bar; D-pad focus model; 10-foot scale; ≥56 px targets | RF-02, RF-03, RF-04, RF-05 | screens 02–08 navigable by remote |
| **S2 · Library & content** | 2 | SAF ingestion + monitored folders; Home hero/rails; Videos; Music list; Queue; Streams; History; destructive dialogs | RF-06, RF-07, RF-09, RF-10, RF-11, RF-21, RF-22 | content browsable; play/queue/resume/clear work by remote |
| **S3 · Playback** | 2 | video player overlay + panels; codec policy (MediaCodecList); HW decode; Chromecast; buffering + buffering state; subtitles (search + appearance); music stage; empty/error states | RF-08, RF-12, RF-13, RF-14, RF-15, RF-16, RF-17, RF-18, RF-19, RF-20, RF-23 | screens 10–12 and 16–18 functional; AV1 default; cast + buffering work |
| **S4 · Settings & search** *(important, non-blocking)* | 3 | full settings tabs (09, 13–15); library search (22–23); OMDb/covers per OQ-A1 | RF-24, RF-25 | screens 09–15, 22–23 functional |
| **S5 · Updater** *(post-v1)* | — | fork Ed25519 updater via GitHub Releases | RF-26 | signed update verifies & installs with the fork key |

## 8. Traceability

### 8.1 Must RFs → component → slice

| RF | Component(s) | Slice |
|---|---|---|
| RF-01 install/launch | `packaging/android/`, `__main__`, `app` | S0, S0.1 |
| RF-02 dark-only | `theme.py`, `ui/SettingsPage.qml` | S1 |
| RF-03 top-bar nav | `ui/Main.qml`, top bar, `ui/*.qml` | S1 |
| RF-04 D-pad + media keys | `ui/` (FocusScope), Android MediaSession/media keys, `shortcuts.py` | S1 |
| RF-05 focus model | `ui/PillButton`, `ui/MediaCard`, focus scopes | S1 |
| RF-06 Home | `ui/HomePage.qml`, `ui/Shelf.qml`, `library.py`, `history.py` | S2 |
| RF-07 Videos | `ui/VideosPage.qml`, `library.py` | S2 |
| RF-08 Music | `ui/MusicPage.qml`, `engine.py` (MediaSession) | S2→S3 |
| RF-09 Queue | `ui/QueuePage.qml`, `engine.py` | S2 |
| RF-10 Streams | `ui/NetworkPage.qml`, `ytdlp.py`, `websites.py`, `engine.py` | S2 |
| RF-11 History | `ui/HistoryPage.qml`, `history.py`, `settings.py` | S2 |
| RF-12 player overlay | `ui/PlayerView.qml`, `engine.py` | S3 |
| RF-13 player panels | `ui/PlayerView.qml`, `engine.py` | S3 |
| RF-14 codec policy | `engine.py` (MediaCodecList), `settings.py`, segmented UI | S3 |
| RF-15 HW decode | `engine.py` (avcodec-hw), `vlcpath.py` | S3 |
| RF-16 Chromecast | `engine.py` (cast/mDNS), `settings.py`, cast button UI | S3 |
| RF-17 network buffering | `engine.py` (network-caching), `settings.py`, segmented UI | S3 |
| RF-18 buffering state | `ui/PlayerView.qml` (overlay), `engine.py` | S3 |
| RF-19 subtitles | `subsearch.py`, `subparse.py`, `ui/SubOverlay.qml`, `settings.py` | S3 |
| RF-20 music stage | `ui/MusicStage.qml`, `ui/MusicBackdrop.qml` | S3 |
| RF-21 media ingestion | `library.py`, `settings.py`, SAF | S2 |
| RF-22 destructive confirm | `ui/` dialogs, `ui/HistoryPage.qml`, `settings.py` | S2 |
| RF-23 empty/error states | `ui/` states, `library.py`, `engine.py` | S3 |

### 8.2 RNFs → decision that satisfies them

| RNF | Decision / mechanism |
|---|---|
| RNF-01 cold start ≤3 s | S0.1 fast-path lifecycle (`single`/`fastlaunch` reworked for Android); lazy QML; splash on cold start only |
| RNF-02 focus ≤16 ms | QML focus states (S1); no hover; GPU-drawn UI (existing QML model) |
| RNF-03 1080p HW decode | `avcodec-hw` with AV1 preference (RF-15); MediaCodecList availability (RF-14); risk R-2 |
| RNF-04 10-foot readability | design system tokens (≥24 px type, 5% overscan margin) from baseline; view-only |
| RNF-05 targets ≥56 px | design rule (baseline); FocusScope hit areas (S1) |
| RNF-06 contrast WCAG AA+ | frozen dark tokens; registered exceptions stay flagged (RN-04) |
| RNF-07 platform min24/target34/ARM/leanback | `packaging/android/` manifest (S0) |
| RNF-08 dark-only | **ADR-0002**: drop light palette + theme switch from `theme.py` (S1) |
| RNF-09 14 languages | `i18n.py` + `locales/*.json` carried over; QA layout gate |
| RNF-10 privacy/security | §4 explicit-action integrations; §5 mitigations; §6 LGPD; ADR-0004 |
| RNF-11 robustness | history/settings validation + damaged-file handling; error states (RF-23) |
| RNF-12 audio continuity | Android MediaSession (platform layer) replacing MPRIS/SMTC (S2/S3) |

### 8.3 Should/Could RFs

RF-24, RF-25 (Should) → S4; RF-27 (Should) → S3 (cast fallback); RF-26 (Could, post-v1) → S5.

## 9. Key technical risks & open decisions

**Risks**
- **R-1 · Toolchain:** PySide6 Android wheels are not officially published; packaging needs a Qt
  for Android build or a python-for-android recipe. *Mitigation:* resolve in S0.1 before S1. For
  **armeabi-v7a (32-bit)** no wheels exist at all (any version/source) — the PySide6/shiboken6
  bindings must be built **from source** for armv7 (ADR-0006, slice S0.2, spike-gated).
- **R-2 · Video path on Android:** desktop renders libVLC frames through `vmem` → NV12
  `QVideoFrame` → `QVideoSink` (enables glass blur over video). Android TV hardware decode +
  SurfaceView + subtitle overlay do not map 1:1, and libVLC 3 disables HW decode for apps using
  video callbacks. *Mitigation:* validate the render path early in S0.1/S3; fallback to
  SurfaceView rendering; re-test subtitles on the HW path (upstream reopens in software when
  subtitles show).

**Open decisions (none blocks a Must item)**
- **OQ-A1 · Metadata provider (OMDb/covers):** not in the current tree (gap G-1). Choose provider,
  key provisioning and cache/clear behaviour before S4.
- **OQ-A2 · Chromecast discovery:** design says DIAL/Cast; current `engine.py` uses libVLC mDNS.
  Confirm the v1 mechanism (mDNS via libVLC vs DIAL) in S3.
- **OQ-A3 · Android HDR:** Windows HDR modules (`hdroutput`/`hdrdisplay`/`hdr10plus`) are dropped;
  decide how HDR10/HLG badges + tone mapping behave on Android TV (badge is in the design, frame 16).

## 10. Architecture Decision Records

See `docs/adr/`:
- **ADR-0001** — Stack: PySide6-android (option A).
- **ADR-0002** — Dark-only theme (drop light + theme switch).
- **ADR-0003** — Android data & storage (app-private, SQLite history, SAF media).
- **ADR-0004** — Integrations & secrets (no telemetry; keys outside repo; explicit actions).
- **ADR-0005** — Update policy (fork Ed25519 key; deferred post-v1).
- **ADR-0006** — 32-bit (armeabi-v7a) Android TV support (from-source PySide6/shiboken6 bindings; spike-gated, slice S0.2).

## 11. Approval

- [x] Approved by the user (date: 2026-12-14).
- Exit criteria: every Must RF tied to a component + slice (§8.1) ✔; every RNF has a decision
  (§8.2) ✔; stack/versions fixed, threats mitigated (§1, §5) ✔; user approval ✔ (2026-12-14).