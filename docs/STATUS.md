# STATUS — Refrata4TV SDLC

- **Current step:** 4 · backend (`sdlc-backend`) — **CLOSED (adjusted scope, approved 2026-12-14).**
  Record + handoff: `docs/04-backend.md`. Ready for step 5 (`sdlc-frontend`) on the user's go-ahead.
- **Step 1 (requirements) — APPROVED 2026-12-14:** `docs/01-requisitos.md` (27 RFs, 12 RNFs, 8 RNs,
  LGPD table). Committed `2dfbacc`.
- **Step 2 (ux-ui) — COMPLETE via existing design deliverables.** Design/UX produced by a different
  agent (the `sdlc-ux-ui` skill is not part of this agent); no new design doc improvised. Sources used
  as-is: Figma prototype (22 locked dark frames), `design/baseline/dark/` (v13), `docs/fork-draft-spec.md`,
  `docs/brand.md`, `docs/android-tv.md`. Dark baseline stays **view-only** (RN-04).
- **Step 3 (arquitetura) — APPROVED 2026-12-14:** `docs/03-arquitetura.md` + `docs/adr/0001..0005`
  (committed `a833fe7`). Stack option A; no inbound API → outbound integration contracts; data =
  settings.json + history.db on app-private storage + SAF; STRIDE; 6 slices (S0..S5); traceability.
- **Step 4 (backend) — CLOSED (adjusted scope, approved 2026-12-14); record + handoff in
  `docs/04-backend.md`:**
  - **Environment:** uv-managed **Python 3.12.16** venv (`.venv`, git-ignored) + **PySide6 6.8.1**,
    **pytest 9.2.0**, **ruff 0.17.7** (system Python 3.14 is incompatible with the pinned PySide6).
  - **Test harness created** (branch had none): `pytest.ini`, `tests/conftest.py` (headless Qt +
    session `REFRATA_DATA` temp), `tests/`.
  - **Slices (all green):** S1a dark-only theme (ADR-0002) + minSdk 23→24 (RNF-07) `ded6750`;
    S1b DATA_DIR Android contract `f1553cb` (ADR-0003); S1c history data-layer `9a13026`; S1d–f
    settings-validation + playlists (RF-10) + subtitles (RF-19) coverage (this step).
  - **Result:** **34 tests pass**; ruff clean on `tests/` + `theme.py`. `settings.py` keeps 9
    pre-existing upstream findings (not introduced here); lint baseline + CI = stage 8.
- **Deferred (handoff in `docs/04-backend.md` §5):** the **S0.1 Android toolchain** (Qt for Android/p4a
  + SDK + JDK 17 + Gradle 8.x wrapper) gates the build and the remaining slices — library via SAF,
  video path, MediaSession, bundled libVLC, Chromecast, brand assets, desktop-only cleanup. The
  "build passing" criterion is verified when an Android environment is available; **not claimed here**.
- **Next:** step 5 (`sdlc-frontend`) on the user's go-ahead. Step 4 closed at the adjusted scope the
  user approved (backend verifiable in this environment complete + green; Android build deferred).
- **Notes:** design/UX questions consult ONLY existing deliverables + project docs. Repo doc language:
  English (pt-BR README mirror only). Working branch: `android-tv-app`. Dark baseline view-only (RN-04).