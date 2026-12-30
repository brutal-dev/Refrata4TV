# 06 — QA (Refrata4TV)

> **Status:** CLOSED with adjusted scope (2026-12-14); TV shell gates appended in §9 (2026-12-15) — matrix built, everything automatable in this
> environment **executed with evidence**, manual scripts written for what cannot be automated here.
> Device/toolchain-dependent execution (the actual TV app) is **deferred**: the TV UI slices (S1–S4)
> are not implemented yet and the S0.1 toolchain is unavailable (`docs/04-backend.md` §5,
> `docs/05-frontend.md` §7). Exit-criteria mapping (honest): §8.
> **Read before:** `docs/01-requisitos.md`, `docs/03-arquitetura.md`.

## 1. Scope & method

- **Executed here:** unit/integration tests of the reusable Python layer (34 pre-existing + 6 new =
  **40 tests, all green**), repo-level static acceptance checks (manifest, gradle, theme, locales).
- **Scripted for device:** 17 manual scripts (M-01…M-17, §5) covering every acceptance criterion
  that needs the Android TV app/emulator/physical device.
- **Recorded:** gaps and defects with severity (§6). Regression run after every change (§7).
- Rule kept: **no test was altered to make it pass**; new tests only add coverage.

Result legend:
- **PASS (auto)** — automated test executed here, green (2026-12-14, §2).
- **PASS (repo)** — repo-level static check executed here (files under version control).
- **PEND** — pending implementation (slice S1–S4 not executed yet); manual script ready.
- **M-xx (deferred)** — manual script written; execution requires toolchain/device.

## 2. How to run (evidence)

```bash
uv venv --python 3.12 .venv
uv pip install --python .venv\Scripts\python.exe PySide6==6.8.1 pytest ruff
.venv\Scripts\python.exe -m pytest -q        # 40 passed in 0.52s  (2026-12-14)
.venv\Scripts\python.exe -m ruff check tests/ # All checks passed!
```

Environment: Windows, uv-managed Python 3.12.16, PySide6 6.8.1, pytest 9.2.0, ruff 0.17.7;
`QT_QPA_PLATFORM=offscreen`; session `REFRATA_DATA` → temp dir (no real user data touched).

### Test inventory (40)

| File | Tests | Guards |
|---|---|---|
| `test_theme_dark_only.py` | 4 | RNF-08, RF-02, RN-02 (dark-only tokens = frozen baseline; brasa accent; light palette gone) |
| `test_packaging_minsdk.py` | 2 | RNF-07 (minSdk 24, targetSdk 34) |
| `test_manifest_leanback.py` | 3 **(new)** | RF-01/RNF-07 (leanback required, touch optional, LEANBACK_LAUNCHER) + LGPD (allowBackup=false) |
| `test_data_dir.py` | 4 | ADR-0003 storage contract (`REFRATA_DATA` override; no dir side effects) |
| `test_history_store.py` | 6 | RF-06/11 data layer, RF-25 folded search, RN-06 clear, LGPD rows |
| `test_settings_validation.py` | 6 | RNF-11 (`_valid`/`_clean_settings`/`_clean_history`), RF-24 persistence |
| `test_playlists.py` | 6 | RF-10 (M3U/M3U8/PLS/XSPF, HLS manifest, UNC/network safety) |
| `test_subparse.py` | 6 | RF-19 (SRT/VTT/ASS, decode fallbacks), RNF-11 (hostile files bounded) |
| `test_i18n_coverage.py` | 3 **(new)** | RNF-09 (14 languages declared; every locale file valid; strings/plurals well-formed) |

## 3. Traceability matrix

### 3.1 Functional requirements (27)

| RF | Acceptance (abridged from `docs/01-requisitos.md`) | Test case(s) | Result |
|---|---|---|---|
| RF-01 install & launch | APK sideloads on API≥24; leanback declared; opens Home with first focus visible | `test_manifest_leanback.py` (3), `test_packaging_minsdk.py` (2); M-01 | PASS (repo: declarations) · M-01 (deferred) |
| RF-02 dark-only UI | No theme switch anywhere; frozen dark palette | `test_theme_dark_only.py` (4); switcher removal `2947c04` (qmllint diff); M-02 | PASS (auto) · M-02 visual (deferred) |
| RF-03 top-bar navigation | Tabs + active indicator; Back on first tab leaves | plan `docs/05-frontend.md` §5/W1; M-02 | PEND (S1) · M-02 (deferred) |
| RF-04 D-pad & media keys | Every remote key maps exactly; no mouse dependency | plan §5/W4; M-02, M-11 | PEND (S1/platform) · M-xx (deferred) |
| RF-05 focus model | Initial visible focus; 3px ring + 1.03; targets ≥56px; overscan-safe | plan §5/W2; M-03 | PEND (S1) · M-03 (deferred) |
| RF-06 Home | Hero resumes from saved `pos` | `test_history_store.py` (resume data: `test_set_position_and_done`, `test_recent_orders_newest_first_and_searches`); M-04 | PASS (auto: data) · M-04 (deferred) |
| RF-07 Videos | Grid + D-pad focus + play-on-OK + sorting | M-05 | PEND (S2) · M-05 (deferred) |
| RF-08 Music + continuity | Background play via MediaSession; Back returns playing | M-11 | PEND (S2/S3) · M-11 (deferred) |
| RF-09 Queue | Current highlighted; context actions; shuffle/repeat/clear | M-05 | PEND (S2) · M-05 (deferred) |
| RF-10 Streams | On-screen keyboard URL; recents; playlists; yt-dlp sites | `test_playlists.py` (6); M-05 | PASS (auto: playlist layer) · yt-dlp/keyboard PEND · M-05 (deferred) |
| RF-11 History | Day grouping; resume on OK; clear = double confirmation | `test_history_store.py` (6), `test_settings_validation.py` (`test_clean_history_normalizes_rows`); M-06 | PASS (auto: data) · UI double-confirm PEND · M-06 (deferred) |
| RF-12 player overlay | Controls on key, hide ~4s; focusable seek; codec/HDR chip | M-07 | PEND (S3) · M-07 (deferred) |
| RF-13 player panels | Menu → tracks/subtitles/speed 0.25–3×/audio/EQ focusable | M-07 | PEND (S3) · M-07 (deferred) |
| RF-14 codec policy | AV1 default; MediaCodecList availability; unavailable faint | M-07 | PEND (S3) · M-07 (deferred) |
| RF-15 HW decode | 1080p HW decode; CPU fallback announced | M-07 | PEND (S3) · M-07 (deferred) |
| RF-16 Chromecast | Cast button; picker; DIAL discovery on LAN | M-10 | PEND (S3; OQ-A2 reconcile) · M-10 (deferred) |
| RF-17 network buffering | 300/1000/3000 presets → `:network-caching`; persisted | M-08 | PEND (S3) · **GAP-01** (§6: keys not in `settings.DEFAULTS` yet) · M-08 (deferred) |
| RF-18 buffering state | Frame 21: scrim 0.70, spinner "Carregando…", D-pad active | M-08 | PEND (S3) · M-08 (deferred) |
| RF-19 subtitles | Explicit search; appearance box color/size; persisted | `test_subparse.py` (6: parse layer); M-09 | PASS (auto: parsing) · appearance keys **GAP-01** · M-09 (deferred) |
| RF-20 music stage | Carousel + glass dock over blur; D-pad transport | M-11 | PEND (S3) · M-11 (deferred) |
| RF-21 ingestion & library | SAF picker + monitored folders; thumbs + durations indexed | `test_data_dir.py` (4: storage contract); M-12 | PASS (auto: contract) · SAF PEND (deferred item, step-4 §5) · M-12 (deferred) |
| RF-22 destructive confirm | Focused dialog, two steps; cancel keeps state | M-06 | PEND (S2) · M-06 (deferred) |
| RF-23 empty & error states | Frame 20 states with CTA; retry; no crash | `test_subparse.py`/`test_playlists.py` (hostile inputs degrade, not crash); M-13 | PASS (auto: input robustness) · UI states PEND · M-13 (deferred) |
| RF-24 full settings (Should) | 7 tabs as frames 09–15; persistence | `test_settings_validation.py` (6: persistence validation); M-02/M-15 | PASS (auto: validation) · tabs PEND (S4) · M-xx (deferred) |
| RF-25 library search (Should) | Grouped results + counts; no-results state (frame 23) | `test_history_store.py` (folded search); M-15 | PASS (auto: fold/search) · UI PEND (S4) · M-15 (deferred) |
| RF-26 updater (Could, post-v1) | Fork Ed25519 key; v1 = releases link/placeholder | — | **Out of v1 scope** (decision 2026-12-14; RN-05/ADR-0005) |
| RF-27 cast fallback (Should) | No device → inform + direct local playback | M-10 | PEND (S3; OQ-03) · M-10 (deferred) |

### 3.2 Non-functional requirements (12)

| RNF | Value | Test case | Result |
|---|---|---|---|
| RNF-01 cold start | ≤3 s (AVD + physical) | M-16 | **PARTIAL on physical (2026-12-23)**: steady cold start on the G1 = 2.62 / 5.21 / 3.94 s (3 runs, `build/spike_startup_probe.ps1`); phases: python init 0.1 s, PySide6 import + shell setup 1.6–3.7 s, QML load + first frame 0.9–2.2 s; first launch after install adds a one-time p4a bundle extraction (~70 s, per install, not per start). Budget straddles the 3 s target on this SoC; AVD reference not measured. Attribution + follow-ups in `docs/STATUS.md` |
| RNF-02 focus latency | ≤16 ms | M-16 | deferred |
| RNF-03 playback perf | 1080p HW decode; AV1 default; CPU announced | M-07 | deferred |
| RNF-04 10-foot readability | ≥24px type; ≥5% overscan margin | frozen design (baseline v13, view-only RN-04); M-14 | PASS (repo: baseline frozen) · M-14 deferred |
| RNF-05 targets | ≥56×56 px | plan §5/W5 (binding after `bb89e3b`); M-03 | PEND (S1) · M-03 deferred |
| RNF-06 contrast | WCAG AA+; exceptions flagged, never silent | `test_dark_tokens_match_frozen_baseline` (tokens = baseline); exceptions on-accent 2.60:1 / faint 3.31–3.63:1 **remain flagged pending user approval (RN-04)**; M-14 spot check | PASS (repo: tokens) · M-14 deferred |
| RNF-07 platform | min 24 / target 34 / ARM / leanback + media keys | `test_packaging_minsdk.py` (2), `test_manifest_leanback.py` (3) | PASS (repo) · ARM build/run M-01 deferred |
| RNF-08 theme | 1 dark theme; zero light paths | `test_theme_dark_only.py` (4); `2947c04` removed the last UI switcher | PASS (auto) |
| RNF-09 localization | 14 languages; layout gate frames 02–23 | `test_i18n_coverage.py` (3) | PASS (repo: files valid) · layout gate M-15 deferred |
| RNF-10 privacy & security | 0 telemetry; egress only explicit; 0 secrets in repo | step 7 (security) owns the audit; M-17 session; keys policy ADR-0004/RN-05 | planned step 7 · M-17 deferred |
| RNF-11 robustness | No crash on bad codec/stream/file; 0 ANR | `test_settings_validation.py` (6), `test_subparse.py` (6), `test_playlists.py` (6), `test_history_store.py` (6) | PASS (auto: input/data robustness) · crash-free session M-13 deferred |
| RNF-12 audio continuity | Music survives screen change; media keys system-wide | M-11 | deferred (MediaSession pending) |

### 3.3 Business rules (8)

| RN | Check | Result |
|---|---|---|
| RN-01 GPL preserved | `LICENSE` + notices present; attribution in README/About | PASS (repo: files present on branch) · About card PEND (S4) |
| RN-02 brand rules | `test_brand_accent_is_brasa` (accent); icon slots = design/M-02 | PASS (auto: accent) · visual M-02 deferred |
| RN-03 VideoLAN independence | README/docs state independence | PASS (repo: README text) · About card PEND |
| RN-04 baseline view-only | Any dark change needs per-item approval + baseline README log | process rule; `2947c04`/`bb89e3b` were user-approved; frozen contrast flags untouched | observed |
| RN-05 update key policy | Fork key only; private key never in repo | post-v1 (RF-26); step 7/8 audit | planned |
| RN-06 double confirmation | Clear history/all/remove | `test_history_store.py::test_remove_and_clear` (data); UI M-06 | PASS (auto: data) · M-06 deferred |
| RN-07 sideloading only | No store submission in v1 | process (distribution) | observed |
| RN-08 codec availability device-driven | MediaCodecList; faint never silent | M-07 | PEND (S3) · deferred |

## 4. Coverage by category (skill step 2)

| Category | Where covered |
|---|---|
| Happy path | history play/resume/recent; playlists M3U/PLS/XSPF; subtitles parse; i18n files |
| Errors & robustness | invalid settings dropped; bad history rows normalized; hostile subtitle files bounded; XSPF DTD rejected; UNC network-path filter; resolver failures → M-13 |
| Boundaries | volume 150 vs 151; uiScale {70,80,90,100}; accent hex lengths; HLS manifest = media; network URLs pass without existence; encodings UTF-8/UTF-16/cp1252 |
| Permissions & platform | manifest leanback/touch/allowBackup; minSdk/targetSdk; `REFRATA_DATA` storage contract |
| Empty / excess data | fresh store; empty-locale guard; empty library & no-results states → M-13/M-15 (design frames 20/23) |

## 5. Manual scripts (device — deferred execution)

Devices (A5): **AVD Android TV API 34, 1080p** + **one physical TV/box** (OQ-01 picks the model).
Evidence per run: screenshots, adb logs, measurement notes, stored under the QA session log.

| ID | Covers | Steps (abridged) | Expected |
|---|---|---|---|
| M-01 | RF-01, RNF-07 | `adb install` v1 APK; open from TV app row/launcher | installs on API≥24; appears in TV row; opens Home |
| M-02 | RF-02/03/04, RN-02 | D-pad across top bar tabs; look for any theme selector; Back on first tab | tabs move focus + indicator; content opens on OK; **no theme switch exists**; Back exits |
| M-03 | RF-05, RNF-02/05 | Enter every screen 02–08; measure targets; try hover-only actions | initial focus visible; ring 3px accent + scale 1.03; all targets ≥56×56 inside safe area; nothing hover-only |
| M-04 | RF-06, RF-11 (resume) | Play video, exit mid-way; Home hero → OK | resumes from saved position |
| M-05 | RF-07/09/10 | Videos grid OK; Music cover OK; Queue row context menu; Streams keyboard URL | play/queue/recents work by remote only |
| M-06 | RF-11/22, RN-06 | History day entries; trigger `Limpar histórico`; cancel; confirm twice | resume on OK; clear only after 2nd confirm; cancel keeps state |
| M-07 | RF-12/13/14/15, RNF-03, RN-08 | Play 1080p; keys → overlay; hide ~4s; Menu panels; speed 0.25–3×; check codec chip; unavailable codec option | overlay/panels per frames 16–17; AV1 default when available; faint/disabled never silent; CPU fallback announced |
| M-08 | RF-17/18 | Set `Leve`/`Padrão`/`Pesado`; open network stream; observe loading | `:network-caching` 300/1000/3000; frame 21 state (scrim, spinner `Carregando…`, D-pad alive) |
| M-09 | RF-19 | Search subtitles (explicit); set box color/size; reopen app | search fires only on action; appearance applied; persisted |
| M-10 | RF-16/27, OQ-A2 | Cast with device on LAN; cast without device | DIAL/mDNS discovery per OQ-A2 decision; no device → inform + direct fallback |
| M-11 | RF-08/20, RNF-12 | Play music; leave screen; remote media keys elsewhere | MediaSession keeps playing; keys system-wide; frame 18 stage |
| M-12 | RF-21 | Add folder via SAF; pick file via system picker; scan | thumbs + durations indexed; items appear (Vídeos/Músicas/Home) |
| M-13 | RF-23, RNF-11 | Empty library; missing file; failed stream; long session | frame 20 states with CTA; retry offered; no crash/ANR |
| M-14 | RNF-04/06 | Physical TV overscan check; type sizes; contrast spot check vs tokens | ≥5% safe margin; ≥24px type; exceptions remain flagged (RN-04) |
| M-15 | RNF-09, RF-24/25 | Switch to each of 14 languages; walk frames 02–23 incl. settings tabs and search | no overflow/truncation; tabs/search functional |
| M-16 | RNF-01/02 | Cold start from launch intent (AVD + physical); rapid D-pad navigation | ≤3 s to first focusable frame; focus ≤16 ms; no dropped keys |
| M-17 | RNF-10, LGPD | Normal use with network monitoring (adb/pcap); trigger each integration explicitly | egress only on explicit action; zero telemetry/analytics |

## 6. Defect & gap log

| ID | Severity | Status | Description |
|---|---|---|---|
| GAP-01 | Medium (pending feature) | open — owner: S3 slice | TV-specific settings keys absent from `settings.DEFAULTS`: `streaming/network-caching` (RF-17), `subtitles/background-color`, `subtitles/background-size` (RF-19). `docs/android-tv.md` maps them to QSettings; implementation must align with the `settings.json` store (ADR-0003). Not a regression — feature not implemented yet. |
| GAP-02 | Low (decision) | open — owner: S3 | OQ-A2: design says DIAL/Cast; current `engine.py` uses libVLC mDNS. Reconcile mechanism before testing M-10. |
| OBS-01 | Tooling (not product) | mitigated | `qmllint` noisy on app QML (Python-injected contexts) → baseline-diff policy (`docs/05-frontend.md` §7), demonstrated in `2947c04`. |
| OBS-02 | Tooling (not product) | open — handoff | No Android build/run in this environment (SDK/JDK17/Gradle8.x/Qt missing) → `docs/04-backend.md` §5. Blocks M-01…M-17 execution. |
| FIXED-01 | — | closed `2947c04` | Light-theme switcher remnant in `SettingsPage.qml` — removed (ADR-0002, decision (l)); verified via qmllint baseline diff + pytest. |
| FIXED-02 | — | closed `bb89e3b` | `fork-project-spec.md` §2 said targets ≥48px vs binding ≥56px — amended with changelog entry (user decision). |

**No high or critical defect is open in the verifiable scope.** All items above are pending-feature
gaps, tooling observations, or closed fixes.

## 7. Regression policy

- Run `.venv\Scripts\python.exe -m pytest -q` + `ruff check tests/` after **every** change (done
  throughout this session: 34 → 37 → 40 green, no test weakened).
- After any fix, the full suite re-runs before commit; manual scripts re-run on device once the
  toolchain exists, in M-xx order, recording evidence per run.
- Lint baseline for pre-existing upstream findings (`settings.py`, 9 findings) is decided in stage 8
  (devops); QA does not silently "fix" them by editing tests or source.

## 8. Exit-criteria mapping (honest)

| Criterion (skill) | Status here |
|---|---|
| "Every acceptance criterion was executed, with evidence" | **Not fully met — deferred by necessity.** Executed with evidence: every repo-level and Python-testable criterion (§3 PASS rows, §2, 40 tests green). Not executable: TV app criteria — the UI slices (S1–S4) are not implemented and the toolchain is absent; all 17 manual scripts are written and ready (§5). |
| "No high or critical defect open; the others were accepted by the user" | **No high/critical defect open** (§6). The pending items (GAP-01/02, OBS-02, deferred M-xx) require the user's acceptance — requested at step-6 closure. |

- [x] User approved the adjusted scope (2026-12-14): matrix + executed automation (40 tests green) +
  manual scripts; device execution deferred with implementation (S1–S4) + toolchain (S0.1). Pending
  gaps GAP-01/GAP-02 and the deferred M-xx scripts accepted with it.

## 9. TV shell gates (implementation phase, 2026-12-15)

The TV shell (desktop harness + screens 02-08 + player stages) now exists. The gates that §8
deferred to device remain deferred; the following were **executed here** against the implemented
UI, with evidence.

### 9.1 Automated execution evidence

- `.venv\Scripts\python.exe -m pytest -q` -> **53 green** (history store, TV security guards,
  dark-only theme, settings validation, i18n coverage, playlists, packaging).
- `tools/lint_gate.py` -> ok (tests clean; src within baseline).
- Design-fidelity loop (`tools/fidelity.py` + `tools/diag_strips.py`): per-screen mean/p95 +
  8x6 region grid in `design/fidelity/REPORT.md`; per-screen geometry passes closed at the
  data floors cataloged in `docs/STATUS.md`.

### 9.2 RNF-06 contrast (script-computed, WCAG 2.2 AA+)

Token pairs used by the TV screens (`Theme` tokens, computed offscreen):

| pair | ratio | verdict |
|---|---|---|
| text / bg | 17.85 | PASS |
| textDim / bg | 7.77 | PASS |
| textFaint / bg | 3.63 | registered exception (flagged, unchanged) |
| accent / bg | 7.47 | PASS |
| onAccent / accent | 2.60 | registered exception (flagged, unchanged) |
| text / surface | 16.28 | PASS |
| textDim / surface | 7.09 | PASS |
| text / surface2 | 14.92 | PASS |
| accent / surface | 6.82 | PASS |
| strokeStrong / bg (UI component, 3:1) | 19.43 | PASS |

The two registered exceptions stay flagged per RNF-06/RN-04 — never silently changed.

### 9.3 RNF-04 type size and margins (FLAGGED — frozen design governs, RN-04)

- Smallest type per screen: hints 16px (the frozen frames place them at h19/h21 nodes),
  Streams sub 18, toast 22 — below "24 px equivalent". The frozen baseline itself carries
  these sizes; RN-04 makes the baseline view-only, so this is **flagged for user approval**,
  not changed.
- Overscan margin: content sits at 80px (4.2% per edge) on every frozen frame (< 5%): same
  flag, same rule.

### 9.4 RNF-05 targets >= 56x56 (matrix)

| screen | interactive targets | size / evidence |
|---|---|---|
| top bar | tabs | hit-nav nodes 183:591-597 / 605-611 / 612-618 / 623-629 / 637-643 (56 tall) |
| 04 | sort chips | visual 40/44 + hit-seg 183:612-615 (56 tall); CTA 163x56; view toggle 56 |
| 05 | dock prev/next 56; play disc 72; covers 190 | >=56 |
| 06 | rows 88; shuffle/repeat/clear 56 | >=56 |
| 07 | input 64; Colar/Reproduzir 64; recents rows 72 | >=56 |
| 08 | rows 64; search 56; clear 56 | >=56 |
| 16 | cluster 72/96/72; action buttons 56; pill 56 | >=56 |
| 18 | dock buttons 56; disc 72; carousel covers 340/260/200 | >=56 |

Every interactive element is >=56 or carries a documented 56px hit rect from the frozen nodes.

### 9.5 Defects and gaps opened in this phase

| ID | severity | description |
|---|---|---|
| D-TV-01 | medium | RN-06 double confirmation missing on "Limpar historico" / "Limpar fila" (buttons land inert with the S4 settings slice). |
| D-TV-02 | low | Streams search box is visual-only (no input wiring until S4). |
| D-TV-03 | low | Equalizer bars are static (no animation). |
| FLAG-01 | - | RNF-04 type/margin vs the frozen frames (9.3) — pending user approval, not changed. |

No high or critical defect is open. Regression re-run after the step-1 fixes: 53 green + lint ok.

### 9.6 Still device-deferred (unchanged)

RNF-01/02/03/07/09/11/12 and manual scripts M-01..M-17 remain deferred until the S0.1
Android toolchain exists (APK build + emulator/device).

### 9.7 Metadata wiring evidence (step 3, 2026-12-15)

Executed with the REAL Library (isolated `REFRATA_DATA` + the installed app's libVLC, the
recipe documented in `docs/STATUS.md`; demo dir holds a generated 6 s clip.mp4 + 8 s tone.wav):

- 04: card shows the real thumb, duration pill and meta `demo · MP4 · 1 MB` (folder · EXT ·
  size joined from the library row).
- 05: header `1 faixa · 0 álbuns · 0:00 no total` (new `library.audioCount/albumCount/
  audioHours`).
- 08: row sub `11:41 · demo · assistido até o fim`. Found + fixed a pre-existing bug: the
  row role is `time`, not `last` — the time was silently missing since the screen was wired.
- 02/06: same guarded `library.info(path)` join. 06's queue sub cannot be shown with the real
  engine (the queue starts empty until playback opens) — deferred to S4/device.
- Harness hygiene: `tvshell` now ALWAYS points `folders` at the demo dir. Before, a fresh
  data dir fell through to the settings DEFAULTS (the user's real ~/Videos + ~/Music) and a
  real Library scanned them (observed once during verification: read-only, artifacts
  deleted, never committed).
- Fidelity loop re-run after the changes: means unchanged within capture noise (±0.01);
  53 tests + lint gate green.
