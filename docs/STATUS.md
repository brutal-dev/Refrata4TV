# STATUS — Refrata4TV SDLC

- **Current step:** 7 · security (`sdlc-seguranca`) — **CLOSED (pending user approval).** Report:
  `docs/07-seguranca.md`. 2 High findings **fixed + retested** (SEC-01 updater startup egress,
  SEC-02 Pillow 67 vulns); observations resolved per user decision (2026-12-15): **OBS-01 fixed**
  (yt-dlp self-update default OFF + guard test `test_ytdlp_self_update_defaults_off`), **OBS-02
  accepted** (gated test stand-ins), **OBS-03 partial** (desktop-only deps `jeepney`/`winrt-*`
  removed from `requirements.txt`; module/QML removal = S0.1/S1 cleanup slice — full worklist in
  `docs/04-backend.md` §5.4), **OBS-04 tracked** post-v1. Suite: 53 tests green; ruff + compileall
  clean. AI review ≠ pentest (noted). Ready for step 8 (`sdlc-devops`) on approval.
- **Design gap found (2026-12-15, user report) — fix authorized (option C) + rename, canvas fix
  pending:** Figma page `00 · Cobertura` (frame `7:2`) still carries the pre-fork icons —
  `logo-lucslabs` (240×240, old app tile) and `symbol-lucslabs` (120×120, upstream prism) — instead
  of the Refrata4TV mark. The 19 screens got the fork mark in their top bars on 2026-12-13 (pattern:
  48×48 tile `23:182` + the 6 mark vectors `65:213..218` on `02 · Home`); the `Logo · Refrata4TV`
  frame was lost from `02 · Componentes` in the restore (`docs/fork-project-spec.md` §7.3 — the repo
  master `src/refrata/resources/brand/refrata4tv-symbol.svg` is the canonical source). **User
  decision (2026-12-15):** option **C** — fix the cover **and** track the app-side icon gaps (§7.4:
  About card `icon-96.png`, packaging `tv_banner`/`ic_launcher` = S1/S4 + packaging, not the cover).
  Cover text also renames "FORK DRAFT · ANDROID TV" → "FORK PROJECT · ANDROID TV". Hero slot =
  rebuild from the repo master (top-bar pattern scaled); **symbol slot variant (bare mark ~120 vs
  removal) still awaits the user's answer** before the canvas mutation. Frame `00 · Cobertura` is
  outside the frozen baseline set (02–23 + `01 · Tokens`), so no baseline capture changes.
- **Developer credit (@brutal-dev) + cover fix decisions (2026-12-15, user):** the fork developer
  tag **@brutal-dev** is credited in the cover attribution, both READMEs (Attribution sections),
  spec §7.5 and the About card footer — additive, upstream credit untouched. Cover symbol slot =
  bare fork mark ~120 (user answer). Repo-side credits committed; the Figma canvas fix (hero
  rebuild + symbol + text rename + credit line) is the remaining step.
- **Rename "fork draft" → "fork project" (2026-12-15, user decision):** the project is no longer
  called "fork draft". `docs/fork-draft-spec.md` → `docs/fork-project-spec.md` (git mv); all in-repo
  references updated (README EN + pt-BR mirror, `docs/README.md`, `android-tv.md`, `brand.md`,
  `01/03/05/06` docs, ADR-0002, this file). The external working draft
  (`refrata-tv-fork-draft-spec.md`, outside the repo) keeps its own name; historical spec entries
  keep the old file name with a note. Changelog + §7.4 in the spec.
- **Language pass (2026-12-15, user report):** docs had pt-BR/English mixed descriptions; standard
  re-confirmed as **English-only** (pt-BR UI literals in code spans / frame names; the
  `README.pt-BR.md` mirror is untouched). Fixed: `01-requisitos.md` acceptance criteria translated
  to English (meaning unchanged, UI literals kept in code spans); `03-arquitetura.md` "não
  verificado" ×2 → "not verified"; `06-testes.md`/`07-seguranca.md` exit-criterion quotes →
  English + bare UI literals → code spans; `05-frontend.md`/`fork-project-spec.md` "large lupa" →
  "large magnifier"; packaging comments (`build.gradle` ×2, `AndroidManifest.xml`,
  `TvActivity.java`) → English. Frame names (pt literals = Figma identifiers) and quoted UI
  literals kept per the `docs/android-tv.md` convention. `tests/` pt strings are fold-test data
  (legitimate); `README.md` was already clean.
- **Branch reorg (user decision 2026-12-15):** `main` is now the **only** working branch and holds
  the Android TV version — `android-tv-app` was fast-forwarded into `main` (pushed:
  `e34611e..82c04a6` on origin) and then `tv-android` + `android-tv-app` were deleted (local and
  remote). Requirements **A2 amended** accordingly; the desktop-only content removal from the tree
  is the S0.1/S1 cleanup slice (`docs/04-backend.md` §5.4).
- **Step 1 (requirements) — APPROVED 2026-12-14:** `docs/01-requisitos.md` (27 RFs, 12 RNFs, 8 RNs,
  LGPD table). Committed `2dfbacc`.
- **Step 2 (ux-ui) — COMPLETE via existing design deliverables.** Design/UX produced by a different
  agent (the `sdlc-ux-ui` skill is not part of this agent); no new design doc improvised. Sources used
  as-is: Figma prototype (22 locked dark frames), `design/baseline/dark/` (v13), `docs/fork-project-spec.md`,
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
    settings-validation + playlists (RF-10) + subtitles (RF-19) coverage.
  - **Result:** **34 tests pass**; ruff clean on `tests/` + `theme.py`. `settings.py` keeps 9
    pre-existing upstream findings (not introduced here); lint baseline + CI = stage 8.
- **Step 5 (frontend) — CLOSED (adjusted scope: groundwork + handoff, approved 2026-12-14); record in
  `docs/05-frontend.md`:**
  - **Audit (measured):** 45 QML + 14 shaders; TV focus/key infra ≈ zero (2 hits); **19 files**
    hover-dependent; `qmllint` exists but is noisy on app QML (Python-injected contexts) → usable
    only as a **baseline diff**; `Main.qml` desktop-shaped (Window + HDR scRGB + tray + Sidebar).
  - **Code change:** `2947c04` — theme switcher row removed from `SettingsPage.qml` (ADR-0002,
    frozen decision (l)); verified by qmllint baseline diff + pytest 34 green.
  - **Plan:** per-frame mapping 02–23 → QML files with TV changes + states (§4); cross-cutting
    workstreams W1–W6 (§5: TopBar, focus model, hover→focus, key map, 10-foot scale, tokens);
    phase order per `docs/android-tv.md` (§6); verification protocol (§7: screenshots vs
    `design/baseline/dark/`, qmllint baseline-diff policy, RNF measurement on device).
  - **Deferred (needs S0.1 toolchain):** actual QML TV implementation, screenshot verification,
    build, performance RNFs (cold start ≤3 s, focus ≤16 ms, 1080p HW decode).
- **Prior-step error found — FIXED (user decision 2026-12-14):** `docs/fork-project-spec.md` §2 said TV
  targets "≥ 48px"; the binding rule is **≥56px** (`docs/android-tv.md` + requirements). Amended the
  spec line + added a dated changelog entry ("Target-size correction", user-approved at step-5
  closure). No other doc referenced 48px.
- **Deferred overall (handoff in `docs/04-backend.md` §5):** the **S0.1 Android toolchain** (Qt for
  Android/p4a + SDK + JDK 17 + Gradle 8.x wrapper) gates the build and the remaining slices —
  library via SAF, video path, MediaSession, bundled libVLC, Chromecast, brand assets, desktop-only
  cleanup, and all frontend verification. **Not claimed as done.**
- **Step 6 (QA) — APPROVED 2026-12-14 (adjusted scope; GAP-01/02 + deferred M-xx accepted); record
  in `docs/06-testes.md`:** traceability matrix for
  all 27 RFs + 12 RNFs + 8 RNs with honest results (PASS auto/repo vs PEND vs M-xx deferred);
  **6 new QA tests** (i18n coverage RNF-09 ×3, manifest leanback/LGPD ×3) → **40 tests green**;
  17 manual device scripts (M-01…M-17); gap log: **GAP-01** (TV settings keys `network-caching` /
  `subtitles/background-*` not in `settings.DEFAULTS` yet — RF-17/19 pending implementation, S3),
  **GAP-02** (OQ-A2 DIAL vs mDNS for cast); no high/critical defect open.
- **Step 7 (security) — report in `docs/07-seguranca.md` (approval pending):** STRIDE mitigations
  verified against code; OWASP Top 10 2021 mapped; egress map (no inbound surface — only
  QLocalServer/socketpair/AF_UNIX); secrets scan clean (tree + full history; telemetry grep 0 hits);
  dependencies audited with pip-audit. **SEC-01 (High, fixed):** updater started at boot phoning
  the upstream api.github.com by default — startup call disabled + regression guard (RF-26/ADR-0005/
  RNF-10). **SEC-02 (High, fixed):** Pillow 12.2.0 → 13.0.0 (67 known vulns; pip-audit clean
  after; architecture §1.1 synced). SEC-03 (Low, desktop-only `reveal()` string command) tracked in
  cleanup. Tests: 52 green (+12: Ed25519 RFC 8032 vectors restored from upstream e34611e, TV
  guards). Residual risks OBS-01…OBS-04 + deferred device verification need user acceptance.
- **Next:** step 8 (`sdlc-devops`) on the user's approval — CI (pytest + ruff + pip-audit baseline),
  signing/rollback/deploy docs; the APK signing key policy (RN-05) is part of it. Device-dependent
  pipeline stages stay deferred with the toolchain handoff.
- **Notes:** design/UX questions consult ONLY existing deliverables + project docs. Repo doc language:
  English (pt-BR README mirror only). Working branch: `main` (since 2026-12-15; formerly
  `android-tv-app`). Dark baseline view-only (RN-04).
