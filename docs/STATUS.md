# STATUS — Refrata4TV SDLC

- **Current step:** 3 · arquitetura (`sdlc-arquitetura`) — starting.
- **Step 1 (requirements) — APPROVED 2026-12-14:** `docs/01-requisitos.md` as written (27 RFs,
  12 RNFs, 8 RNs, LGPD table; no open question blocks a Must item). Committed `2dfbacc`.
- **Step 2 (ux-ui) — COMPLETE via existing design deliverables.** The design/UX was produced by a
  different agent (the `sdlc-ux-ui` skill is not part of this agent, so it was not run and no new
  design doc was improvised). Authoritative design sources, used as-is:
  - Figma prototype (fileKey `wh52BNYV7Z7gChOkzSweRf`): page `03 · Telas` — 22 locked dark frames
    (02–23) + `01 · Tokens` + `02 · Componentes`.
  - `design/baseline/dark/`: 22 PNG captures + `census.json` (v13) + `README.md` (view-only policy,
    baseline log (a)–(o)).
  - `docs/fork-draft-spec.md` (canonical proposal), `docs/brand.md`, `docs/android-tv.md`.
  - Dark baseline stays **view-only** (RN-04): palette/layout changes need explicit per-item approval.
- **Pending:** step 3 outputs — `docs/03-arquitetura.md`, API/module contract, `docs/adr/`.
- **Next:** step 3 → user approval → step 4 (`sdlc-backend`).
- **Notes:** for any design/UX question, consult ONLY the existing deliverables + project docs
  (no improvising, no other-agent skill). Repo doc language: English (pt-BR README mirror only).
  Docs live in `docs/` numbered by step. Working branch: `android-tv-app`.