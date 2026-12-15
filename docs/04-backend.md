# 04 — Backend (Refrata4TV)

> **Status:** CLOSED with adjusted scope (2026-12-14, user-approved).
> **Read before:** `docs/01-requisitos.md`, `docs/03-arquitetura.md`.
> This step delivers the backend that is **verifiable in the current environment** (test harness +
> Python-testable slices). The Android-toolchain-dependent work is **deferred with a handoff plan**
> (§5); the "build passing" exit criterion is verified when the toolchain is available.

## 1. Scope & outcome

The port **reuses** the upstream Refrata Python layer (engine, library, settings, history, i18n,
integrations). The TV work verifiable here is: the test harness, the dark-only theme, the platform
floor fix, the Android data-dir contract, and coverage of the reused business logic the TV app
depends on.

The Android **build/run** and the Android-specific adaptations (SAF library, video path,
MediaSession, bundled libVLC, Chromecast) require the **S0.1 toolchain** (Qt for Android /
python-for-android + Android SDK), which is **not available in this environment**. They are deferred
(§5). No "passing build" is claimed here.

## 2. Environment (how to reproduce)

```bash
uv venv --python 3.12 .venv          # system Python is 3.14; pinned PySide6 6.8.1 needs ≤3.13
uv pip install --python .venv\Scripts\python.exe PySide6==6.8.1 pytest ruff
.venv\Scripts\python.exe -m pytest                      # 34 passed
.venv\Scripts\python.exe -m ruff check tests/ src/refrata/theme.py
```

`.venv/` is git-ignored; `.pytest_cache/` and `.ruff_cache/` self-ignore (each writes its own
`.gitignore`). `tests/conftest.py` sets `QT_QPA_PLATFORM=offscreen` and a session `REFRATA_DATA`
temp folder, so tests never touch real user data and need no display.

## 3. Slices implemented (all green)

| Slice | Commit | What it does |
|---|---|---|
| **S1a** dark-only + minSdk | `ded6750` | `theme.py` dark-only (ADR-0002); `minSdk` 23→24 (RNF-07); pytest harness (`pytest.ini`, `conftest.py`) |
| **S1b** DATA_DIR contract | `f1553cb` | `settings.resolve_data_dir()` (ADR-0003); Android glue sets `REFRATA_DATA` to app-private storage |
| **S1c** history data-layer | `9a13026` | `HistoryStore`/`fold` tests — LGPD personal data, resume (RF-06/11), search (RF-25) |
| **S1d–f** logic coverage | (this step) | settings validation (`_valid`/`_clean_*`, RNF-11); playlists M3U/PLS/XSPF + UNC safety (RF-10); subtitle SRT/VTT/ASS parsing + decode (RF-19) |

- **Tests:** 34 passed. **Lint:** ruff clean on `tests/` + `theme.py`.
- **Pre-existing (upstream, not introduced here):** `settings.py` carries 9 ruff findings
  (I001, F401×3, B023×3, S110, BLE001) — left as-is (some intentional, e.g. the defensive
  `except Exception: pass`). A project-wide lint baseline + CI is **stage 8** (devops).

## 4. Backend traceability (Must RFs)

| RF | Backend component | Status |
|---|---|---|
| RF-02 dark-only | `theme.py` | done + tested (S1a) |
| RF-07 platform floor | `packaging/android` minSdk 24 | done + tested (S1a) |
| RF-06/11 resume/history | `history.py`, `settings.py` | logic covered (S1c); Android storage deferred (§5) |
| RF-10 streams | `playlists.py`, `ytdlp.py` | playlist parsing covered (S1e); yt-dlp/Android deferred |
| RF-19 subtitles | `subparse.py`, `subsearch.py` | parsing covered (S1f); OpenSubtitles/Android deferred |
| RF-21 ingestion | `library.py` | Android SAF deferred (§5) |

RF-01/03/04/05/08/09/12–18/20/22/23 are UI/QML or engine-runtime concerns → step 5 (frontend) and
the Android toolchain. The outbound integration contracts (OpenSubtitles, yt-dlp, cast, updater) are
documented in `docs/03-arquitetura.md` §4; there is **no inbound API**.

## 5. Deferred Android work (handoff)

Blocked on the **S0.1 toolchain**. When an Android environment is available, in order:

1. **Toolchain (S0.1):** install Android SDK (cmdline-tools, platform-tools, build-tools,
   `platforms;android-34`) + **JDK 17** (AGP 8.5.2 requires 17; this machine has 25) + **Gradle 8.x**
   (AGP 8.5.2 is incompatible with the machine's Gradle 9.9.3) — add a `gradlew` wrapper pinned to
   8.x. Wire Qt for Android / python-for-android so `TvActivity` extends `QtActivity` and loads
   `src/refrata/ui/Main.qml`. Gate: `Main.qml` renders in an ARM emulator.
2. **Brand assets (phase 1):** the manifest references `@mipmap/tv_banner`, `@mipmap/ic_launcher`,
   `@style/Theme.Refrata4TV`, `@string/app_name` — create them from `refrata4tv-symbol.svg` + the
   dark tokens.
3. **Remaining backend slices:** library via SAF (content URIs); video path (SurfaceView vs
   QVideoSink, HW decode + subtitle interaction); MediaSession (replaces MPRIS/SMTC); bundled
   libVLC; Chromecast (libVLC cast/mDNS).
4. **Desktop-only cleanup** (architecture §2.1 Remove list; reference graph mapped 2026-12-15 —
   executed in S0.1/S1, where `__main__.py`/`ui/*.qml` are reworked anyway, and verifiable by
   build; done so far: desktop-only deps `jeepney`/`winrt-*` removed from `requirements.txt`,
   2026-12-15):
   - **Python modules to drop:** `quicklook.py`, `tray.py`, `mediakeys.py`, `mpris.py`,
     `mpris_wire.py` (imports `assoc`+`mpris` — drop together), `aisubs.py`, `assoc.py`,
     `hdroutput.py`, `hdrdisplay.py`, `reopen.py`.
   - **`__main__.py` (~70 refs):** imports (quicklook/tray/mediakeys), `AppParts` fields
     (quicklook/tray/mediakeys/assoc) + `cleanup()` steps, build wiring (instantiations,
     context properties `quicklook`/`tray`/`winassoc`/`hdrout`/`aisubs`, RTX `native_available`
     block, `hdrdisplay.gpus`/`ctl.rtxGpu`, `hdrout.attach(win)` + `reopen_with` block,
     `tray.showRequested`, Linux-MPRIS/`MediaKeys` block), `AppParts(...)` call.
   - **`app.py`:** `rtxGpu`/`nvidiaRtx()` (~81-86); `reveal()` (~157-171, also closes security
     SEC-03 — check QML callers first); tray comment (~107).
   - **`settings.py`:** desktop keys `quickLook`, `background`, `hdrOutput` (+validation branch
     ~101), `rtxVsr`, `rtxHdr`, `aiSubs`, `aiSubsTranslate` (DEFAULTS + `_mk` properties) —
     coordinate with QML readers and the step-4 validation tests.
   - **`engine.py`:** `native_available()`/native path (~507, ~521, ~1496) — **do not drop
     before the R-2 video-path decision** (S0.1/S3); the many "reopen" hits are internal
     software-reopen logic, NOT `reopen.py`.
   - **QML files to drop:** `QuickPlayer.qml`, `PipWindow.qml`, `HdrBanner.qml`,
     `MiniPlayer.qml`, `RtxLayer.qml`. **Blocks to remove:** `Main.qml` (hdr properties
     ~17-20/35/67-68, `tray.background` ~132/485, `MiniPlayer` ~386, `QuickPlayer` ~498-530,
     `PipWindow` ~558-588, `HdrBanner` ~590-591); `PlayerView.qml` (`hdrOut`/`outWhite`/
     `outPeak` ~145/238-241/601, AI-subs panel ~994-1012+). Keep `UpdateBanner.qml` (updater
     is deferred, not removed) and the video-pipeline shaders (R-2 pending).
   - **`native/` (Rust crate):** `asr.rs`, `dxgihook.cpp`, `rtx.cpp` + `lib.rs` registrations
     (`asr::*`, `dxgi_*`, `register_qml`) + Cargo/build.rs — needs cargo verification and the
     R-2 decision; keep `hdr10plus.rs` (frame-16 HDR badge, OQ-A3). The crate is not built or
     packaged for Android until S0.1 decides the video path.
   - **`tools/`:** desktop packaging (`build_appimage.py`, `build_linux.py`, `msix.py`,
     `site_deploy.py`) — decide together with the upstream reference docs (`development.md`,
     `microsoft-store.md`, assumption A8) in the same slice.
   - **Verification for the slice:** pytest + compileall + dangling-reference grep + qmllint
     baseline diffs + the S0.1 build.
5. **Lint baseline + CI (stage 8):** add a ruff config (ruleset + decide fix/ignore for the 9
   pre-existing `settings.py` findings); wire pytest + ruff + build into CI.

## 6. Approval (adjusted scope)

- [x] User accepted closing step 4 with adjusted scope (2026-12-14): the backend verifiable in this
  environment is complete + green; the Android build/toolchain slices are deferred with the handoff
  above (§5).
- Exit-criteria mapping: Python-testable slices done ✔; tests passing (34) ✔; lint clean on new code
  ✔; **build passing — deferred** (needs the S0.1 toolchain; tracked in §5, not claimed here).