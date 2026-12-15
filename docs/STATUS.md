# STATUS — Refrata4TV SDLC

- **Current step:** 4 · backend (`sdlc-backend`) — **starting** (step 3 approved and closed).
- **Step 1 (requirements) — APPROVED 2026-12-14:** `docs/01-requisitos.md` as written (27 RFs,
  12 RNFs, 8 RNs, LGPD table; no open question blocks a Must item). Committed `2dfbacc`.
- **Step 2 (ux-ui) — COMPLETE via existing design deliverables.** Design/UX was produced by a
  different agent (the `sdlc-ux-ui` skill is not part of this agent); no new design doc improvised.
  Authoritative sources used as-is: Figma prototype (22 locked dark frames 02–23 + tokens),
  `design/baseline/dark/` (v13), `docs/fork-draft-spec.md`, `docs/brand.md`, `docs/android-tv.md`.
  Dark baseline stays **view-only** (RN-04).
- **Step 3 (arquitetura) — APPROVED 2026-12-14:** `docs/03-arquitetura.md` + `docs/adr/0001..0005`.
  Stack option A (PySide6-android), versions pinned + Android toolchain/libVLC "não verificado"
  (phase 0.1); layered single-process app, **no inbound API** → outbound integration contracts;
  data = settings.json + history.db (SQLite) on app-private storage + SAF; STRIDE model; 6 slices
  (S0..S5) tied to RFs; traceability RF→component→slice + RNF→decision. Flags: gap G-1 (OMDb not in
  code), risks R-1 (toolchain) / R-2 (video path), open decisions OQ-A1/A2/A3. ADR-0002: `theme.py`
  light palette + switch must be dropped in S1.
- **Pending:** start step 4 (`sdlc-backend`) — backend/services/engine layer for Android TV + tests.
- **Next:** step 4 → user approval → step 5 (`sdlc-frontend`).
- **Notes:** for any design/UX question, consult ONLY existing deliverables + project docs (no
  improvising, no other-agent skill). Repo doc language: English (pt-BR README mirror only). Docs
  live in `docs/` numbered by step. Working branch: `android-tv-app`. Dark baseline view-only (RN-04).