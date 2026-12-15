# STATUS — Refrata4TV SDLC

- **Current step:** 4 · backend (`sdlc-backend`) — **in progress.** Environment prepared and the
  **first backend slice done + green** (6 tests pass, ruff clean on the slice files). See below.
- **Step 1 (requirements) — APPROVED 2026-12-14:** `docs/01-requisitos.md` (27 RFs, 12 RNFs, 8 RNs,
  LGPD table). Committed `2dfbacc`.
- **Step 2 (ux-ui) — COMPLETE via existing design deliverables.** Design/UX produced by a different
  agent (the `sdlc-ux-ui` skill is not part of this agent); no new design doc improvised. Sources used
  as-is: Figma prototype (22 locked dark frames), `design/baseline/dark/` (v13), `docs/fork-draft-spec.md`,
  `docs/brand.md`, `docs/android-tv.md`. Dark baseline stays **view-only** (RN-04).
- **Step 3 (arquitetura) — APPROVED 2026-12-14:** `docs/03-arquitetura.md` + `docs/adr/0001..0005`
  (committed `a833fe7`). Stack option A; no inbound API → outbound integration contracts; data =
  settings.json + history.db on app-private storage + SAF; STRIDE; 6 slices (S0..S5); traceability.
- **Step 4 (backend) — progress:**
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
- **Pending (step 4):** remaining backend slices — settings/history **Android DATA_DIR** (needs the
  S0.1 toolchain to know the app-private dir), library/engine adaptations. **Android build/run is
  deferred** (S0.1 toolchain not available in this environment); backend logic is tested in Python.
  Global lint baseline + CI = stage 8 (devops); the repo has no ruff config yet.
- **Next:** continue step 4 slices (or checkpoint per user direction) → approval → step 5
  (`sdlc-frontend`).
- **Notes:** design/UX questions consult ONLY existing deliverables + project docs. Repo doc language:
  English (pt-BR README mirror only). Working branch: `android-tv-app`. Dark baseline view-only (RN-04).