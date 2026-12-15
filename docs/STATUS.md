# STATUS — Refrata4TV SDLC

- **Current step:** 4 · backend (`sdlc-backend`) — **CHECKPOINTED (paused) 2026-12-14.** Python-testable
  slices done + green (3 slices, 16 tests); the remaining backend slices + the Android build are
  **blocked on the S0.1 toolchain**, unavailable in this environment. Not marked approved — the step's
  full exit criteria (build passing + all slices) need the Android toolchain. See below.
- **Step 1 (requirements) — APPROVED 2026-12-14:** `docs/01-requisitos.md` (27 RFs, 12 RNFs, 8 RNs,
  LGPD table). Committed `2dfbacc`.
- **Step 2 (ux-ui) — COMPLETE via existing design deliverables.** Design/UX produced by a different
  agent (the `sdlc-ux-ui` skill is not part of this agent); no new design doc improvised. Sources used
  as-is: Figma prototype (22 locked dark frames), `design/baseline/dark/` (v13), `docs/fork-draft-spec.md`,
  `docs/brand.md`, `docs/android-tv.md`. Dark baseline stays **view-only** (RN-04).
- **Step 3 (arquitetura) — APPROVED 2026-12-14:** `docs/03-arquitetura.md` + `docs/adr/0001..0005`
  (committed `a833fe7`). Stack option A; no inbound API → outbound integration contracts; data =
  settings.json + history.db on app-private storage + SAF; STRIDE; 6 slices (S0..S5); traceability.
- **Step 4 (backend) — checkpointed (in progress, paused):**
  - **Environment ready:** uv-managed **Python 3.12.16** venv (`.venv`, git-ignored) with
    **PySide6 6.8.1**, **pytest 9.2.0**, **ruff 0.17.7**. (System Python is 3.14 — incompatible with
    the pinned PySide6 6.8.1, hence the 3.12 venv.)
  - **Test harness created** (branch had none): `pytest.ini` (testpaths=tests, pythonpath=src),
    `tests/conftest.py` (headless Qt offscreen + `qapp` fixture), `tests/`.
  - **Slice S1a (dark-only + platform floor) — done, green:**
    - `src/refrata/theme.py`: removed the `light` palette, `_cache` forces dark, `_p`/`_on_setting`
      dark-only (ADR-0002). QML `theme.dark` consumers keep working (always dark); the SettingsPage
      theme toggle is now a no-op (its removal is stage-5 frontend).
    - `packaging/android/app/build.gradle` + README: **minSdk 23 → 24** (RNF-07; was a discrepancy).
    - **Tests:** `tests/test_theme_dark_only.py` (4), `tests/test_packaging_minsdk.py` (2) — **6 passed**.
    - **Lint:** `ruff check` clean on `theme.py` + `tests/` (fixed a pre-existing I001 import gap).
  - **Slice S1b (DATA_DIR Android contract, ADR-0003) — done, green:**
    - `settings.py`: extracted `resolve_data_dir(environ)` (pure, testable); `DATA_DIR` value unchanged.
      Documents the Android contract — the platform glue sets `REFRATA_DATA` to the app-private dir
      (that glue wiring stays in S0.1, toolchain-coupled).
    - `tests/conftest.py`: session `REFRATA_DATA` → temp folder (importing settings never touches real
      user data). `tests/test_data_dir.py` (4): override wins, LOCALAPPDATA default, home fallback, purity.
    - **Tests:** 10 passed. **Lint:** new code clean; `settings.py` still carries **9 pre-existing**
      ruff findings (I001, F401×3, B023×3, S110, BLE001) — upstream code, not introduced by this slice.
  - **Slice S1c (history data-layer tests) — done, green:** `tests/test_history_store.py` (6) guards
    the SQLite watch-history store (LGPD personal data), the accent-insensitive `fold` search key and
    resume/position rules (RF-06/RF-11, RF-25). Pure logic + temp SQLite; **16 passed** overall.
- **Blocked on (next real blocker):** the **S0.1 Android toolchain** (Qt for Android / python-for-
  android + SDK, or an emulator/device) — needed to compile/run the module and do the remaining
  backend slices: library via SAF, video path (SurfaceView vs QVideoSink), MediaSession, bundled
  libVLC, Chromecast. The user takes the environment to their own Android setup (or decides later).
- **Also pending (step 4):** desktop-only cleanup (risky without a build to verify); **lint baseline +
  CI = stage 8** (no ruff config yet; decide the ruleset and whether to fix/ignore the pre-existing
  upstream findings in `settings.py`).
- **Reproduce the test env:** `uv venv --python 3.12 .venv`; `uv pip install --python
  .venv\Scripts\python.exe PySide6==6.8.1 pytest ruff`; then `.venv\Scripts\python.exe -m pytest`
  (16 pass) and `-m ruff check tests/ src/refrata/theme.py`.
- **Next:** resume step 4 (remaining backend slices) once the Android toolchain is available →
  approval → step 5 (`sdlc-frontend`). Do NOT advance to step 5 until step 4's exit criteria are met.
- **Notes:** design/UX questions consult ONLY existing deliverables + project docs. Repo doc language:
  English (pt-BR README mirror only). Working branch: `android-tv-app`. Dark baseline view-only (RN-04).