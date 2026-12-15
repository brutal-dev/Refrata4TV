# STATUS — Refrata4TV SDLC

- **Current step:** 2 · ux-ui (`sdlc-ux-ui`) — **pending start** (step 1 approved and closed).
- **Step 1 (requirements) — APPROVED 2026-12-14:** `docs/01-requisitos.md` approved as written
  (27 RFs, 12 RNFs, 8 RNs, LGPD table; no open question blocks a Must item). Interview answers:
  sideloading APK; min API 24 / target 34; v1 = phases 1+2 (settings 09/13–15 and search 22–23
  important non-blocking); all 14 upstream languages; no telemetry, third parties only by explicit
  action; cold start ≤3s, focus ≤16ms, 1080p HW decode, buffering 300/1000/3000ms; no fixed
  deadline; QA = emulator + physical device; updater deferred to post-v1.
- **Pending:** start step 2; `docs/02-ux-ui.md` + prototype review (the Figma prototype already
  exists — 22 locked dark frames + tokens, baseline v13 in `design/baseline/dark/`).
- **Next:** step 2 (`sdlc-ux-ui`) → approval → step 3 (`sdlc-arquitetura`).
- **Notes:** design sources: `docs/fork-draft-spec.md`, `docs/android-tv.md`, `design/baseline/dark/`.
  Repo doc language: English (pt-BR README mirror only). Docs live in `docs/` numbered by step.
  Working branch: `android-tv-app`. Dark baseline stays view-only (RN-04): palette/layout changes
  need explicit per-item approval.