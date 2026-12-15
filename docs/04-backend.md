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
4. **Desktop-only cleanup:** drop `aisubs`/`quicklook`/`tray`/`mpris`/`mediakeys`/`hdroutput`/
   `reopen`/`assoc` once a build can verify nothing imports them.
5. **Lint baseline + CI (stage 8):** add a ruff config (ruleset + decide fix/ignore for the 9
   pre-existing `settings.py` findings); wire pytest + ruff + build into CI.

## 6. Approval (adjusted scope)

- [x] User accepted closing step 4 with adjusted scope (2026-12-14): the backend verifiable in this
  environment is complete + green; the Android build/toolchain slices are deferred with the handoff
  above (§5).
- Exit-criteria mapping: Python-testable slices done ✔; tests passing (34) ✔; lint clean on new code
  ✔; **build passing — deferred** (needs the S0.1 toolchain; tracked in §5, not claimed here).