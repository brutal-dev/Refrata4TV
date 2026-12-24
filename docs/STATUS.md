# STATUS — Refrata4TV SDLC

- **SDLC status (2026-12-15): all 8 steps CLOSED** — step 8 (`sdlc-devops`) approved by the user
  with adjusted scope; step 7 (`sdlc-seguranca`) approved 2026-12-15 (report `docs/07-seguranca.md`;
  2 High findings fixed + retested — SEC-01, SEC-02; OBS-01 fixed, OBS-02 accepted, OBS-03 partial
  → S0.1/S1 slice, OBS-04 post-v1; residual §9 items 4–6 accepted; AI review ≠ pentest noted).
  Suite: 53 tests green; ruff + compileall clean.
- **Next phase (post-SDLC): implementation** — S0.1 toolchain (Qt for Android / p4a, JDK 17,
  Gradle 8.x, fork keystore) then S1–S4 slices (`docs/03-arquitetura.md` §7; handoffs
  `docs/04-backend.md` §5, `docs/05-frontend.md` §7), device QA M-01…M-17 (`docs/06-testes.md` §5),
  first signed release via the step-8 gated pipeline (`docs/08-deploy.md`).
- **Implementation phase started (2026-12-15):** first S1 increment — the TV shell is runnable on
  **desktop** as a harness: `src/refrata/ui/tv/TvShell.qml` (top bar, focus model + ring, 10-foot
  scale, ≥56px targets, dark-only tokens) + isolated `src/refrata/tvshell.py`
  (`python -m refrata.tvshell`; 1920×1080 window, keyboard stands in for the D-pad: arrows
  navigate, Enter/OK selects, Esc/Back leaves; isolated data dir). The Android APK remains gated
  on the S0.1 toolchain (Qt-for-Android, R-1).
- **Screens 02–08 implemented (2026-12-15, S1):** `ui/tv/` now carries Home (02/03), Videos (04),
  Music (05), Queue/A seguir (06), History (08), Streams (07) + an Ajustes placeholder (09, S4),
  loaded per tab by `TvShell.qml` (tab order Início·Vídeos·Músicas·A seguir·Histórico·Streams·Ajustes).
  Layouts follow the frozen baseline captures (hero+shelf, grid+sort chips, now-playing band+cover
  shelf, queue with current-row highlight+equalizer, day-grouped history with resume chips, streams
  URL field+recents). Mock data until S2 wires library/history; on-screen TV keyboard and playback
  land with their slices. All 8 QML files load clean offscreen (roots=1, no errors).
- **Hero layout fix (2026-12-15, `3b7cffb`):** user screenshot + offscreen geometry dump showed the
  hero's nested RowLayout distributed unpredictably (text column collapsed to 420px with a gap
  before the art panel; titles/CTA invisible). Rebuilt with explicit anchors + fixed sizes
  (art panel right-anchored 400px, elided text column, fixed 420px progress, 260px CTA). Verified
  structurally: art x=1424 w=400, column x=40 w=1360, CTA 260x56. Awaiting user re-test.
- **Home fidelity pass vs Figma 23:180 (2026-12-15):** user reported hero spacing + card art off
  design. Measured the frozen frame via Figma metadata (1920x1080 canvas) and rebuilt Home on its
  exact numbers: page margins 80, hero 1760x400 @(80,140) padding 64, gaps 16/27/20/34, art panel
  760w, title 64px, progress 480/298, CTA 163x56; shelf cards 360x279 (art 360x202 + centered
  title/meta), film-frame placeholder icon 52/96 (replaces empty outline); top bar brand 48x48 @80,
  tab hits 56, search @108. Videos cards get the same film icon. Offscreen dump matches design
  nodes (hero icon @(332,140) 96x96 etc.). Awaiting user re-test.
- **Layout validation policy (2026-12-15, user alignment):** the TV-shell QML is the **S1 increment,
  not a final validated artifact**. Layout fidelity is validated at three checkpoints, not ad hoc:
  (1) per-screen fidelity pass against its Figma frame whenever the screen is touched (current
  practice, e.g. Home vs 23:180); (2) a full visual + a11y audit pass of screens 02–08 vs the
  frozen baseline captures at S2 closure / pre-release, honoring the spec's mandatory QA gates
  (node-by-node WCAG contrast computed by script, geometric sanity, visual scale; `sdlc-ux-a11y-check`)
  and the RN-04 baseline-diff rule (any visual change needs supervised unlock + record);
  (3) on-device RNF/10-foot + D-pad validation on the Android TV target once the S0.1 toolchain
  exists (desktop harness cannot cover it). Functional slices S2–S4 proceed in parallel; layout
  polish does not block them.
- **S3 playback increment landed (2026-12-15):** `ui/tv/PlayerOverlay.qml` (frame 16 glass overlay:
  back, -10s/OK/+10s cluster, title block, seek row, volume pill; frame 21 buffering scrim 0.70 +
  accent spinner; controls auto-hide 4 s; D-pad OK/←→/↑↓/Back) renders the picture through the
  upstream `ui/VideoPipeline.qml` sink (`player.addSink(vp.videoSink)`); `TvShell.qml` opens it
  via `openFiles(demoMedia, idx)` from Home CTA/cards and Videos grid (`signal playRequested`),
  Back closes it before leaving. `tvshell.py` wires the real `Engine` (libVLC via vlcpath) with a
  stub fallback + `demoMedia` context; `tools/make_test_media.py` generates demo media
  (tone.wav + pattern.gif). Smoke: GIF decodes video (21 frames, playing), WAV audio, shell +
  overlay load with zero QML errors; 53 tests + lint gate green. Deferred inside S3: frame 17
  panels, 18 music player, RF-14 codecs, RF-17 buffering policy, RF-19 subtitles; Music/Queue/
  Streams entry points; on-device RNF.
- **Design-fidelity loop landed (2026-12-15, user approval of option (a)):** ffmpeg 9.1
  (gyan.dev zip; winget refused user-scope from admin context) at
  `%LOCALAPPDATA%\..\Temp\opencode\ffmpeg` + numpy (requirements-dev.txt). `tools/fidelity.py`
  spawns the harness (control file + HWND file), captures each screen (ffmpeg gdigrab desktop +
  client-rect crop) and diffs vs `design/fidelity/ref` (native 1920x1080 Figma renders via MCP)
  with numpy per-region metrics + heatmaps + `design/fidelity/REPORT.md` (first pass committed,
  `8773e09`). Known artifact: the harness client rect settles at 1912x1049 (Qt windowing), so
  captures are scaled with an explicit note — the pixel metric is a tripwire; heatmaps + the
  geometry dump are the visual/numeric read. Fixes landed along the way: build() keeps
  settings/theme alive (GC nulled the QML context), window titleSuffix for concurrent instances,
  ASCII-only window title. Next: resolve the client-geometry artifact, then a fix pass per
  deviation (checkpoint 2 of the layout-validation policy).
- **S2 wired + S3 entry points (2026-12-15, `6f8afa1`):** screens consume real backends —
  Home hero/shelf from `settings.history` (resume chip/progress + empty state), Videos grid from
  `library.videoModel` (real thumbs when the Thumbnailer produced one, film icon else) +
  "Reproduzir tudo" via `library.paths("video")`, Music from `library.musicModel` + band bound to
  the player, Queue from `player.queue` (current-row highlight), History from
  `settings.historyAll` (paged SQLite model), Streams recents and player prev/next wired to the
  engine. TvShell gained `playPath/playList`; screens emit `playRequested(path)` /
  `playListRequested(paths, idx)`. Harness seeds the demo folder on fresh data dirs (no folder UI
  until S4) and rescans once. Smoke: scan finds the demo wav; zero QML errors with library present
  and null; 53 tests + lint gate green. Still open in S2/S3: on-screen TV keyboard + streams slice,
  history day-grouping, RF-14/17/19, frames 17/18 panels, S4 Ajustes.
- **Music stage + overlay-import fix (2026-12-15, `2afae98`):** audio now opens its own stage —
  `MusicPlayer.qml` implements frame 18 (13:239: glow backdrop, 5-cover carousel 200/260/340/260/200
  with centre ring, glass dock 1400×96 r32 with 78px accent play, now-playing well, eq, volume) and
  TvShell routes by `player.isAudio`. Two real bugs surfaced: `PlayerOverlay.qml` imported
  `"../VideoPipeline.qml"` — invalid QML (imports take no file path), so **the video overlay had
  never loaded** since S3 (the engine smoke was Python-level only); now a directory import
  (`import "../"`). Stub player methods were plain defs (invisible to QML without `@Slot`) and
  `addSink` needed the Engine's `QObject` type; the overlay info line is assembled from
  `videoWidth/Height/Fps` (Engine has no `videoInfo` string). Smoke: wav → music stage, gif →
  video overlay, zero QML errors; 53 tests + lint gate green. Open: pixel-level visual diff of the
  music stage (multi-monitor BitBlt/gdigrab capture returns zeros now — first capture did show the
  stage; user re-test pending), dock shuffle/repeat/queue buttons are visual placeholders.
- **Music-stage fidelity pass (2026-12-15):** icons now come from `ui/Icon.qml` (the project
  glyph set; `iconColor` added, default unchanged) instead of ad-hoc text glyphs; carousel covers
  are empty squares like the frame (artwork only when the track has one); dock/carousel geometry
  re-taken node-by-node from 13:239 as absolute offsets. `tools/audit_music.py` masks the capture
  (accent ring/eq/progress, well edges) and the deltas match the design within ±1px (ring 340²
  centre (1010,510), eq @816 cy 882, progress 3px @902, well_left 500, play disc 54 @878). Also
  fixed: a PowerShell round-trip had double-encoded MusicPlayer.qml (em-dash mojibake in the well)
  — file rewritten as clean UTF-8; capture workflow now uses `ffmpeg gdigrab title=<window>` which
  is immune to the multi-monitor/DPI topology that broke BitBlt crops.
- **Fidelity loop made trustworthy + diagnosis (2026-12-15, `ba3a0ac`):** the old loop's numbers
  were lying — one process fed several commands left the window frozen on its first screen while
  the control log showed every command processed, and stale harness windows won the title match.
  `tools/fidelity.py` now spawns ONE process per screen with a unique title suffix, captures by
  `gdigrab title=` (exact 1920×1080 client), and reports an 8×6 region grid; `tools/diag_strips.py`
  writes side-by-side reference-vs-capture strips (`design/fidelity/diag/`). Refs for frames 16/18
  added (native export). Stage routing is deterministic now (extension list OR `isAudio`; stub
  player keeps the opened list); PlayerOverlay paints an opaque backdrop. Trustworthy means:
  02 6.49 · 04 10.5 · 05 6.1 · 06 7.73 · 08 8.21 · 07 10.29 · 16 6.71 · 18 4.36. Diagnosis from
  the strips: (a) glow backdrop is a RadialGradient where the frame carries an SVG asset;
  (b) reference renders Inter while the harness renders Segoe UI Variable per spec line 69
  (frozen stack, Inter = fallback) — text-edge diff is an expected floor; (c) icons are the
  project's Fluent glyphs vs the frame's Lucide vectors; (d) data-driven content (queue length,
  titles) differs from the mock by design. Decisions pending with the user before the fix pass:
  background SVG asset, icon set (Lucide vs Fluent), typography (keep frozen stack vs bundle
  Inter for the TV shell).
- **Design assets landed for frame 18 (2026-12-15, c8fc795):** user approved the market-practice
  recommendations (assets from the design tool, one icon language per frozen surface, package the
  design typeface). Glow + play rings exported from Figma as PNG with the gaussian blur BAKED
  (QtSvg has no feGaussianBlur; the SVG export measured 2-3x weaker than the frame); glow halved
  to 750x540 (3.6MB -> 156KB) at the frame's exported bounds; measured glow ratio vs reference
  0.998. Lucide icons (prev/next/shuffle/repeat/queue/volume/pause/note + play triangle) wired as
  SVG assets at the design offsets. Frame 18 mean error 4.36 -> **2.37** (worst region 10.0);
  remainder is typography (Inter reference vs Segoe harness) and data-driven covers. Next steps:
  bundle Inter for the TV shell (decision 3), then per-screen asset+geometry passes 02-08 driven by
  the region grid, user validating each artifact before the next screen.
- **Canvas rebuild + Inter + frame-07 pass (2026-12-15, `8a8f54a`):** the screen canvas IS the
  design frame now — TvShell overlays the 96px top bar (part of every frozen frame) on top of
  full-canvas screens; layout screens compensate (topMargin 144 = 96+48, Home 140). Streams
  rewritten node-by-node from 19:192 with the frame Lucide vectors (search/link/clipboard/globe);
  top-bar search glyph replaced by the frame vector. Inter (OFL, variable) bundled and registered
  in Theme (tvDisplayFont/tvTextFont) — desktop stack untouched. Fidelity: **07 10.02 -> 3.94**
  (worst region 34.1 -> 21.4), no regressions elsewhere (02 6.1 / 04 10.58 / 05 6.37 / 06 7.81 /
  08 8.49 / 16 6.73 / 18 2.36). 53 tests + lint green. Next: per-screen pass 02-08 (04 is now the
  worst at 10.58), top-bar brand-mark pass, user validating each strip before the next screen.
- **Frame-04 pass (2026-12-15, `4cd666f`):** Videos.qml rewritten node-by-node from 9:2 —
  header 150/186/262, sort segment @(80,316) 533x52 with active pill + 56px hit rects
  (183:612-615), Reproduzir tudo/Adicionar pasta/view-toggle at design offsets, 4x2 grid
  @(80,420) step 440x320 with 360x279 cards (art 360x202, film icon 52, duration pill h24,
  progress 336x5, centered title 24 / meta 20), hint @(80,1040) 16px. Frame Lucide vectors as
  assets (sort-recentes/nome/duracao/tamanho, plus, view-toggle, filmframe). Text sizes
  calibrated from node heights (h24->20, h29->24, h22->18, h19->16, Inter). Fidelity:
  **04 10.58 -> 8.61** (worst region 34.0 -> 16.2); remainder is data-driven thumbs/titles and
  the shared top-bar brand mark. 53 tests + lint green. Next: 08-historico (worst now 8.49),
  then 06/05/02/16 and the top-bar brand-mark pass.
- **Frame-08 pass (2026-12-15, `1d5f90a`):** History.qml rewritten node-by-node from 19:240 —
  header 150/186/262, search 419x56 @(1180,190), Limpar 217x56 @(1623,190), day sections via
  ListView section on role "day" (Hoje/Ontem/weekday-date, 26px) + rows 1760x64 step 78 (thumb
  84x47 + film icon 22, title 22 Bold, sub 18 with HH:mm from row `last`, resume chip ending
  x=1640, count @(1660,21.5)), hint @(80,1016) 16px. Trash vector as asset. Fidelity:
  **08 8.49 -> 7.15** (worst region 31.4 -> 28.5); remainder is data-driven rows vs the mock
  (real history != mock titles/days). Data gap: history rows carry no category ("Filmes"), so
  the mock's per-row category is omitted until the model exposes it. Next: 06-aseguir (7.81),
  16 (6.73), 05 (6.38), 02 (6.11), then the top-bar brand-mark pass.
- **Frame-06 pass (2026-12-15, `2ef5174`):** Queue.qml rewritten node-by-node from 19:134 —
  header 150/186/262; shuffle/repeat icon-only buttons (28px icons, 56px hits) @(1480/1540,196),
  Limpar fila 168x56 @(1672,180); rows 1760x88 @(80, 320+100n): current line accent-soft +
  equalizer bars (47:118-121) + accent title (measured on the reference), index @(32,30) 20px
  elsewhere, thumb 56x56 @(88,16) + note 28, title 22 Bold @(170,16), sub 18 @(170,50); hint
  @(80,850) 16px. Vectors as assets: note28/shuffle28/repeat28. The tvshell STUB now seeds the
  demo queue at bootstrap (harness behavior) so queue screens capture with rows; the real engine
  starts empty. Data gap: queue entries carry no artist, mock shows one. Fidelity:
  **06 7.81 -> 5.21** (p95 11.67). Next: 04 (8.62, data-driven thumbs), 08 (7.15), 16 (6.73),
  05 (6.26), 02 (6.11), then the top-bar brand-mark pass.
- **Frame-16 pass (2026-12-15, `90e45fe`):** PlayerOverlay controls rewritten at 13:180
  offsets (back 64 @(80,60); cluster 72/96/72 @(808/912/1040, 504/492/504); title block
  700/736/800; seek y=846 track 1520x6 @(160,852); action row y=900 with Faixas/
  Velocidade/Sono/A seguir + quick toggles @(1656/1720/1784); volume pill 320x56
  @(1520,28); hint @(80,1030)). Frame vectors as assets (pause36, tracks, speed, sleep,
  queue-next, shuffle24, repeat24, cast, volume22). **Bug fixed:** assets/play.svg was the
  skip-forward glyph (svg16 t3) — replaced with the real triangle (svg04 v4); MusicPlayer/
  Streams/Videos CTAs affected. Fidelity: **16 6.73 -> 6.07, p95 10.67 -> 4.0** (chrome
  collides; remainder = video area + mock title + transient volume pill). Omitted: mock
  HDR10+/codec chips (no HDR/codec metadata on the engine) and the video-area caption
  (describes decoded video). Next: 05-musicas (6.26, not yet node-by-node), 02-home (6.11),
  then the top-bar brand-mark pass.
- **Frame-05 pass (2026-12-15, `0c36b55`):** Music.qml rewritten node-by-node from 11:106 —
  header 150/186/262; dock 1760x132 @(80,320) (art 88 + note 36, OUVINDO AGORA 16px, title 26
  Bold, sub 18, equalizer 46:118-121, prev/next 56, play disc rings 84/80 + accent 72 + glyph 30);
  "Para ouvir" 32 Bold @(80,510); cover shelf 190x190 step 300 @(80,580) with focus ring around
  the cover; hint @(80,1020). Fidelity: **05 6.26 -> 4.84** (worst region 24.7 -> 13.5). Data
  gaps: mock sub/dock carry album counts, total time, artist/album — library/stub carry only
  what dockSub() assembles. Next: 02-home (6.11), then the top-bar brand-mark pass.
- **Frame-02 pass (2026-12-15, `9ff0da6`):** Home.qml rewritten node-by-node from 23:180 —
  hero 1760x400 @(80,140) (art panel 760 right + gradients + film 96, CONTINUE ASSISTINDO
  @(64,64), title 64 Light @(64,104), sub @(64,208), progress 480x6 @(64,252), CTA 163x56
  @(64,292)); shelf title @(80,596) + Ver tudo @(1620,604); cards 360x279 @(80,660) step 392;
  hint @(80,1010). tvshell: REFRATA_DATA setdefault + idempotent demo-history guarantee so
  history-driven screens capture with rows. Fidelity: **02 6.11 -> 5.46**; residual (worst
  22.1 at cards 3-4) is the data floor — real history holds the 2 demo rows, mock shows 4
  cards; geometry of existing cards collides. Per-screen geometry passes DONE: 02/04/05/06/07/
  08/16/18. Remaining geometry item: top-bar brand mark; remaining residuals are data floors.
- **Top-bar brand mark pass (2026-12-15, `76420c9`):** the 48x48 brand box is invisible on the
  frozen frames (measured bg at edges/fill); the glyph is the frame's monitor icon composed of
  its vectors (128:270-275: screen outline, gradient bars, glow triangle, hinge dot, stand) at
  the design offsets, each Image origin compensating the vector ink inset. Assets brand-monitor/
  stand/bar-left/bar-right/dot/triangle. QtSvg drops the vectors' drop-shadow (glow not rendered;
  documented). Side-by-side crops tracked: design/fidelity/diag/brand-ref.png vs brand-cap.png.
  **GEOMETRY PASSES COMPLETE (02/04/05/06/07/08/16/18 + top bar).** Remaining fidelity residuals
  are data floors only (real library/history/queue vs mock content), documented per screen.
  Next: user validation of the artifacts, then QA gates (sdlc-qa) and the S0.1 Android toolchain.
- **Step-1 validation pass (2026-12-15, `29017c2`):** cross-validated every strip + targeted
  ref-vs-capture crops (02 hero, 04 sort, 07 input, 08 header, 16 actions). Fixed: 04 Nome/
  Tamanho icons un-swapped + bright chip labels + full-opacity icons; 16 action-row buttons
  filled surface2 (frame shows filled, not outline); 08 day label bold. Title-weight
  experiment: crops suggested heavier than Font.Light and the ink ratio (1.81x) pointed at
  700, but whole-frame means AND title-band RMSE (Light 34-55, Demi/Bold 46-64) say Light is
  the pixel truth — the crop impression was the reference's AA halo. Light kept. Best-so-far
  means: 02 5.44 / 04 8.57 / 05 4.83 / 06 5.2 / 07 3.91 / 08 7.13 / 16 6.0 / 18 2.35.
- **Step-3 metadata pass (2026-12-15):** honest metadata wiring verified against a real
  Library (isolated REFRATA_DATA + the installed app's libVLC recipe above): 04 card meta
  `folder · EXT · size` + duration pill + real thumb; 05 header `N faixa(s) · M álbum(s) ·
  H:MM no total` (new library.audioHours/albumCount); 08 sub `HH:MM · folder · status` —
  fixed a pre-existing bug: the row role is `time`, not `last` (the time was silently
  missing). 02/06 carry the same guarded join; 06's queue sub needs queue rows (real engine
  starts empty) — deferred to S4/device. Harness fix: tvshell now ALWAYS points `folders`
  at the demo dir (a fresh data dir fell through to the settings DEFAULTS = the user's real
  ~/Videos + ~/Music). Plural fixes: `1 vídeo` / `1 faixa`. Evidence: docs/06-testes.md §9.7.

- **Engine validated (2026-12-15):** the libVLC extracted from the main project (installed desktop
  app `AppData\Local\Programs\Refrata\_internal\vlc` — matches vlcpath candidate #2) loads via
  python-vlc: **libVLC 3.0.24 Vetinari**, `Instance` + media object OK. Recipe to point the app at
  an existing libVLC without vendoring binaries: set `PYTHON_VLC_LIB_PATH=<dir>\libvlc.dll`
  (plus `PYTHON_VLC_MODULE_PATH`, `VLC_PLUGIN_PATH`, `os.add_dll_directory`); `vlcpath.configure()`
  honors `PYTHON_VLC_LIB_PATH` first. Next increment: **S3 playback**.
- **Step 8 (DevOps) deliverables landed (2026-12-15):** CI pipeline `.github/workflows/ci.yml`
  (lint baseline gate → pytest → pip-audit → secrets scan) + gated release pipeline
  `.github/workflows/release.yml` (tag → checks → signed APK → GitHub Release + checksums); lint
  baseline decision as `tools/lint_gate.py` + `tools/lint_baseline.json` (tests/ strict, 224 legacy
  `src/` findings budgeted per file, fail-on-new); `docs/08-deploy.md` (publish / rollback /
  monitoring, secrets vault + repo-variable gate, ~$0 costs, inbound HTTPS/CDN/WAF N/A, zero
  telemetry). All verifiable stages green locally (53 tests, ruff tests clean, pip-audit clean,
  secrets scan clean, YAML valid); the Android build/publish stages are a gated template until
  S0.1 (toolchain + fork keystore). **CLOSED — user approval 2026-12-15 (adjusted scope).**
- **Design gap (2026-12-15, user report) — RESOLVED on the canvas:** Figma page `00 · Cobertura`
  (frame `7:2`) had carried the pre-fork icons (`logo-lucslabs` 240×240 + `symbol-lucslabs` 120×120)
  instead of the Refrata4TV mark, while the 19 screens got the fork mark in their top bars on
  2026-12-13. **Resolution (2026-12-15):** the cover now shows a single **centered fork mark** (the
  6 canonical vectors `186:228..233` — body `#0C0D10`, prism Brasa `#FF7A2F`, base/foot `#2A2B32`,
  gradient beams — over the glow ellipse `7:3`); the old two-slot layout was replaced. Eyebrow
  `7:6` = "FORK PROJECT · ANDROID TV" and attribution `7:9` ends "… fork por @brutal-dev" (user
  decisions: option **C** fix + rename + credit); both re-centered on x=960 and verified by
  screenshot (gate C); mark rebuilt from the repo SVG master (frame `192:2`, ~255 body) after a group-resize produced artifacts (user decision 2026-12-15). App-side icon gaps stay tracked in `docs/fork-project-spec.md` §7.4 (About
  card `icon-96.png`, packaging `tv_banner`/`ic_launcher` = S1/S4 + packaging). `00 · Cobertura` is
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
  English (pt-BR README mirror only). Working branch: `dev` (since 2026-12-15, user decision;
  formerly `main`/`android-tv-app`). `main` only receives validated slices. Dark baseline
  view-only (RN-04).

- **Session close (2026-12-15):** implementation phase — the post-SDLC validation protocol's
  etapas 1-3 are done and pushed (step 1 `29017c2`/`4c87021`, step 2 `48405b2`, step 3
  `82b57c3`). Pending: etapa 4 = S0.1 Android toolchain (blocked: no Qt-for-Android wheel,
  no adb/SDK, JDK 25 vs AGP 8.5.2, no libVLC-for-Android, signing secrets) — STOPPED for
  user approval before starting. Device gates (RNF-01/02/03/07/09/11/12, M-01..M-17) stay
  deferred with it.
- **Branch workflow (2026-12-15, user decision):** supersedes the "main only" reorg note above —
  bugs keep surfacing during validation, so ongoing work happens on the `dev` working branch
  (cut from `main` at `59b1eb0`, the validated baseline); `main` only receives slices that were
  tested and validated (regression green + fidelity/verification evidence), merged per slice.

- **S0.1 unblock (2026-12-15, user decisions):** feasibility survey for phase 0.1 (Qt for
  Android toolchain). The official path is `pyside6-android-deploy` (shipped with PySide6
  >= 6.5, on top of python-for-android/buildozer) + PySide6 Android wheels on download.qt.io
  (6.8.0-6.12.1, arm64-v8a and x86_64) + NDK r28c + Android SDK + JDK 17+. The tool is
  **Unix-host only**, and libVLC-for-Android is NOT published on get.videolan.org (phase-2
  concern; 0.1 renders QML without the engine — the harness stub pattern covers it).
  `docs/android-tv.md` risk 1 ("PySide6 Android wheels are not published officially") and the
  0.1 row ("ARM emulator") are STALE — correction proposed with the S0.1 slice; lines to
  review: android-tv.md risk 1 + phase table row 0.1. User decisions: (a) build on local
  WSL2 Ubuntu (distro install started); (b) verify 0.1 on an x86_64 emulator on this PC
  (host is x86_64); (c) the Android leg aligns to desktop PySide6 6.8.x. Signing stays
  user-side (phase 3); the packaging/android gradle skeleton vs p4a-generated APK tension is
  recorded for the S0.1 slice decision.

- **S0.1 in progress (2026-12-15):** the WSL optional feature was enabled
  (`wsl --install --no-distribution`, elevated shell) but it requires a Windows reboot; the
  user authorized it and the reboot is scheduled (`shutdown /r /t 60`). The Ubuntu distro
  package is installed; the WSL bootstrap (`build/wsl_bootstrap.sh`, dev-only, not committed
  because core.autocrlf would rewrite its line endings) runs right after the reboot: deploy
  venv outside the project (PySide6 6.8.3 host + buildozer + Cython), Android wheels 6.8.3
  cp311 (x86_64 + aarch64), NDK r28c + SDK via the pyside-setup download script. The
  Windows-side Android SDK (cmdline-tools for the x86_64 emulator + adb) download was
  interrupted by the reboot and resumes idempotently after it.

- **S0.1 toolchain up (2026-12-15, post-reboot):** WSL2 Ubuntu live; deploy venv outside the
  project on uv-managed CPython 3.11 (the 6.8.3 android_deploy tool refuses host Python > 3.11
  and the 6.8.3 android wheels are cp311 — the whole 6.8.x leg is pinned to 3.11); wheels
  6.8.3 (x86_64+aarch64) downloaded; NDK r28c + SDK via the pyside-setup **v6.8.3-tagged**
  download script into `~/.pyside6_android_deploy`; Windows SDK + x86_64 AVD `refrata4tv`
  (tv_1080p) created and **boot verified** (`sys.boot_completed=1`). `pyside6-android-deploy
  --dry-run` passes with project_dir = `packaging/android-deploy/` (app ships as the refrata
  wheel installed into the deploy venv; desktop-only modules therefore do not block packaging
  — the 5.4 cleanup slice retires them for real) and `--extra-modules Quick,Controls,Layouts`
  (the QML scanner cannot see QML inside the wheel). Known packaging wart recorded here until
  5.4 lands: extra-modules is a guess-able list, and the tool's get_ast crashes with an
  UnboundLocalError instead of reporting a SyntaxError (a UTF-8 BOM in the entry file tripped
  it; the entry is now BOM-free). buildozer refuses to run as root (interactive prompt, EOF
  under the tool's check_call, and stdin does not reach it even piped); the dev loop therefore
  runs as a dedicated non-root WSL user `dev` (default user via /etc/wsl.conf), created by
  copying the root caches (venv/wheels/NDK) instead of re-downloading. First real x86_64
  build started with --keep-deployment-files for inspection. Dev-loop discipline recorded
  after repeated PowerShell quote mangling (nested quotes / `$`): every WSL/su command that
  contains `$` or quotes lives in a script file under build/ (dev_build.sh, dev_preinstall.sh,
  wsl_bootstrap.sh, emulator_verify.ps1), invoked plainly. Also: buildozer 1.5.0 runs
  `pip install --user` (venvs refuse) — dev_preinstall.sh pre-installs its host-tool list into
  the deploy venv; p4a needs host `zlib1g-dev`.
- **Workspace relocated (2026-12-15, user decision):** the project moved from
  `<old-temp-ws>` to `<repo-root>` (session moved there too. Placeholder convention: `<repo-root>` = workspace root, `<old-temp-ws>` = pre-move temp workspace, `<wsl-home>` = WSL user home — local absolute paths stay out of the repo).
  The move left `docs/fork-project-spec.md` re-encoded (UTF-8 read as cp1252 -> mojibake on
  every accented/symbol line); verified the ONLY real edit was the working-clone path update,
  rebuilt the file from the committed bytes + that edit (UTF-8, no BOM), diff is now 1 line.
  `build/dev_build.sh` already carried the new path; venv survived the move (53 tests green);
  the stale project-local `.buildozer` (1 GB, absolute paths to the old location, interrupted
  host-CPython build) was removed for a clean rebuild, which is running from the new path
  under the `.wslconfig` caps (8 GB RAM / 8 cores - the previous attempt died with the WSL VM
  under host memory pressure). WSL-side caches (`<wsl-home>`: venv, wheels, NDK r26b, SDK)
  are unaffected by the Windows-side move.
- **S0.1 recipe crash root-caused; packaging mechanism fixed (2026-12-15):** the build reached
  the generated PySide6 recipe and died copying `QtLayouts.abi3.so` — the guessed
  `--extra-modules Quick,Controls,Layouts` had been persisted into pysidedeploy.spec
  (`[qt] modules`), and the recipe template (no existence guard, unlike its local-libs/plugins
  loops) emits `Qt<name>.abi3.so` copies for every entry. The 6.8.3 android wheel has no
  `QtControls` (the Python module for QtQuick.Controls is `QtQuickControls2`) and no `QtLayouts`
  (Layouts is QML-only; its plugin ships inside the wheel). Fixed: `[qt] modules` is now
  `Core,Gui,Qml,Widgets,Quick,QuickControls2,Multimedia` (all present in the wheel; `Qml` also
  triggers the libpyside6qml copy; the flag is gone from dev_build.sh — the spec is the source
  of truth, no union drift). Two structural findings recorded: (1) the tool's `cleanup()`
  deletes buildozer.spec + .buildozer + deployment/ at the START of every run — buildozer.spec
  is regenerated with fixed `include_exts = py,png,jpg,kv,atlas,qml,js` (no ttf/json: bundled
  fonts fall back to the system family — theme.py degrades gracefully; revisit in a packaging
  slice), and there are no incremental builds with this tool; (2) the "refrata wheel installed
  into the deploy venv" premise had NO shipping mechanism — p4a builds target site-packages
  from recipes + pip only (a local-wheel requirement would drag desktop deps PySide6==6.8.1 /
  native Pillow through pip, and plain paths trip p4a's PEP 508 parsing). The tool's intended
  flow is source.dir: `build/stage_android_src.py` now stages src/refrata into the deploy
  project_dir before each build (excludes _keys.py — git-ignored API keys — and __pycache__;
  gitignored, regenerable). main.py docstring corrected. Desktop-only modules ship inert
  (the TV chain imports none of them; vlcpath.configure() returns None off-Windows, engine
  degrades to the stub without python-vlc) until §5.4.
- **S0.1 staging hardened: import-closure staging + spec-read guard (2026-12-16):** the
  second build attempt died in the deploy tool's AUTODETECTION branch (`_find_dependent_qt_modules`
  raising on `libQt6AxContainer_x86_64.so`): the `[qt] modules` read came back empty for that run
  (the spec on disk was correct — verified byte-level, no BOM, parses fine; the file mtime proves
  it predates the run), so the tool scanned the staged Python for PySide6 imports and hit
  `quicklook.py`'s Windows-only `from PySide6.QtAxContainer import`. Fixes, all in build/ (dev-only,
  gitignored): (1) `stage_android_src.py` is now CLOSURE-BASED — it stages the transitive
  intra-package import closure of the entry chain (android_entry -> tvshell) plus `__init__`,
  computed by AST: 18 modules kept (TV chain + engine's real deps colorinfo/hdr10plus/opening/
  websites/trace/ytdlp, whose Windows-only and native imports are all lazy or platform-guarded;
  engine's module-level `import vlc` degrades to the stub player on Android by design), 24
  desktop-only modules dropped (quicklook included — the autodetection poison is gone, and the
  APK no longer ships dead desktop code ahead of §5.4); `from . import __version__` binds an
  attribute of `__init__`, not a submodule — the closure follows module names only; a post-stage
  self-check fails loudly if any staged module imports a non-staged src module; `_keys.py` is
  never staged. (2) `check_spec_modules.sh` guards the `[qt] modules` read before the tool runs —
  an empty read aborts loudly instead of silently entering the fragile autodetection branch.
  (3) `dev_build.sh` runs stage -> guard -> deploy. Also noted: the tool's "Found 'import PySide6'
  in file 0" warning is cosmetic (its f-string evaluates `{0}` at definition time); and the host
  `.wslconfig` memory cap was lowered 8GB -> 4GB (2026-12-16: after a Windows restart the WSL VM
  could not be created — HCS `ERROR_NO_SYSTEM_RESOURCES` — with basalt holding ~21 GiB page-locked
  and ~5 GiB free).
- **S0.1 build reached final packaging; host `zip` gap fixed (2026-12-16):** with closure
  staging + the spec guard in place, the build passed config, all recipes (shiboken6, PySide6
  module copies) and died at the qt bootstrap's `assemble_distribution` -> `create_python_bundle`
  with `sh.CommandNotFound: zip` (p4a zips the stdlib bundle via the host `zip`). Installed
  `zip unzip` and added `zip` to the wsl_bootstrap apt list. Also established: the deploy tool's
  `[qt] modules` read is INTERMITTENTLY empty across runs (drvfs on /mnt/c) — in the previous
  run the guard read the spec's 7 modules seconds before the tool itself saw empty and took the
  autodetection branch; thanks to closure staging that branch is now safe (the scanner sees only
  the 18 staged modules; its ELF-dependency expansion added Network + OpenGL, both with
  `.abi3.so` in the wheel) and `update_config` wrote the expanded 9-module list back into the
  spec — both branches (spec-read and autodetect) now converge to a valid package. `java` is
  present for the upcoming gradle stage.
- **S0.1 slice merged to main (2026-12-16, user instruction):** PR #1 (dev -> main, updated
  to describe the slice) merged with a merge commit (`0173a10`), preserving the 11 dev commits
  as the slice history. This advances the 2026-12-15 branch policy at the user's explicit
  direction: main now carries the S0.1 toolchain + packaging slice with the 0.1 emulator
  verification still pending (the x86_64 debug APK build was in flight). Local `main` was
  fast-forwarded without checkout (`git fetch origin main:main`) so the running build on `dev`
  was undisturbed; ongoing work continues on `dev`, next slices merge per PR.
- **S0.1 emulator crash root-caused; spec-order fix (2026-12-16):** the x86_64 debug APK built
  and launched (kivy splash visible), then SIGSEGV (NULL deref) in `qtMainLoopThread`. Crash
  buffer backtrace: `libQt6Multimedia JNI_OnLoad` -> `QJniEnvironment::getJniEnv()` (libQt6Core)
  during `QtLoader.loadLibraries` (System.load in list order). The run's `--qt-libs` had
  Multimedia FIRST. CORRECTION to the earlier "intermittent empty [qt] modules read" diagnosis:
  the behavior is deterministic. `android_deploy.main` only reads an existing spec when
  `--config-file` (-c) is passed; without it `config_file=None` -> `create_config_file`
  overwrites pysidedeploy.spec with defaults and `existing_config_file=False`, so modules come
  from the autodetect branch `list(set(modls))` — a per-run nondeterministic order
  (PYTHONHASHSEED). The guard script read the spec BEFORE the tool overwrote it, which masked
  this. libQt6Multimedia's JNI_OnLoad needs the global JNI env initialized by loading Core
  first; a Multimedia-first load dereferences it null. Fix: dev_build.sh now passes
  `-c pysidedeploy.spec`, and the spec `[qt] modules` is the full 9-module list in load-safe
  order `Core,Gui,Qml,Widgets,Quick,QuickControls2,Multimedia,Network,OpenGL` (Core/Gui before
  Multimedia; Network/OpenGL are the transitive deps the ELF expansion had added — all have
  `.abi3.so` in the 6.8.3 wheel). Rebuild + emulator verification to follow.
- **S0.1 tool patch for the module-order bug (2026-12-16):** follow-up to the crash entry
  above — the `-c` fix alone cannot work: upstream `Config.__init__` (deploy_lib/config.py)
  assigns `self.modules = []`, whose setter writes `""` into the in-memory configparser
  right after the spec file is read, so `get_value("qt","modules")` is always empty and the
  spec-read branch is dead code; the tool always takes the `list(set(...))` autodetect
  (nondeterministic per-run order — the earlier "intermittent" behaviour was this coin
  flip, not drvfs). Verified: a fresh `BaseConfig` read returns the spec value while the
  live run still autodetected. Fix: `build/patch_pyside_deploy.py` (idempotent, asserted
  single occurrence) replaces the clearing assignment with `self._modules = []`;
  `dev_build.sh` applies it before every run. Post-patch `--dry-run -v`: "Using existing
  config file", zero autodetect warnings, exit 0. `--qt-libs` will now carry the spec
  order (Core/Gui before Multimedia). Real rebuild + emulator verification to follow.
- **Local-config / env audit (2026-12-16, user request):** scanned tracked files for local
  configuration info. Env-var VALUES: none leaked — only GitHub Actions secret/variable
  NAMES appear in docs/workflows (correct practice); real secrets stay in the provider vault
  and the git-ignored .env (ADR-0004 / RNF-10; CI secrets-scan gate active). The build/
  scripts (dev_build.sh, wsl_bootstrap.sh, patch scripts) are git-ignored, so the WSL user
  `dev`, venv/wheel/NDK absolute paths and the VIRTUAL_ENV/PATH exports never entered the
  repo. Local paths DID enter two committed docs: docs/STATUS.md (workspace-relocation
  entry and this entry, as quoted paths (sanitized the same day),
  docs/fork-project-spec.md (working-clone path). Fix (user approval,
  same day): sanitized to the placeholder convention; git history still contains them (history
  rewrite = separate decision). Also added `packaging/android-deploy/*.apk` to .gitignore
  (the debug APK was untracked-but-not-ignored). Non-issues: tests/test_data_dir.py uses a
  fake `tester` path (fixture); tools/build_appimage.py globs `/mnt/c/Users` username-
  agnostically; all secret/password matches are policy docs or code, no real secrets.
- **Commit/docs sanitization rule now lives in the sdlc-referencias skill (2026-12-16, user
  decision):** `09-editores-git.md` (Git reference used by devops/backend/frontend) gained a
  "Sanitização de caminhos locais" rule — commits, PR titles/bodies and Git-adjacent records
  (STATUS/ADR/changelog) must not contain local absolute paths (OS username, user home, temp
  dirs, WSL home); use `<repo-root>`/`<old-temp-ws>`/`<wsl-home>` placeholders or repo-relative
  paths; env-var values and secrets stay out (names ok). `sdlc-referencias/SKILL.md` Regras
  points at it so the rule is visible whenever the skill loads. Skills live in user-level
  config (`~/.config/opencode/skills`), outside the repo — the skill files themselves are not
  committed here.
- **Per-column verification target rule in sdlc-referencias skill (2026-12-16, user
  decision):** the skill's "Regras" now define the authoritative conferência target per
  column, not just the official homepage: Custo/limites -> official plans/pricing page;
  versão -> official registry (npm/PyPI/GitHub releases); licença -> LICENSE/repo;
  disponibilidade/descontinuação -> official changelog/blog. The table link is the entry
  point; the homepage does not always carry the column's data. One SKILL.md edit covers all
  25 reference files. (Link-check script and per-decision logging were offered and not
  selected for now.)
- **High-impact stack decisions now asked with recommendation (2026-12-16, user decision):**
  sdlc-referencias gained a Regra: for high-impact catalog lines (framework/runtime, db,
  auth, email, hosting/CI, build/tests) the agent must ask the user before deciding, with a
  fixed format: 2-4 catalog candidates (cost + verification status), tradeoffs, market
  practice and an indicated recommendation; the user's answer (or motivated override) goes
  into the ADR. Trivial choices keep the current flow (agent picks by requirements, ADR,
  user approves at stage exit). Scope chosen over "always ask" to avoid question fatigue.
- **S0.1 target-Python pin to 3.11 for the cp311 wheels (2026-12-16, user decision):** the
  order-fix run got past the Multimedia JNI_OnLoad SIGSEGV but died at
  `UnsatisfiedLinkError: libpython3.11.so not found, needed by libshiboken6.abi3.so`:
  p4a's built-in python3 recipe builds CPython 3.14.2 (libpython3.14.so) while the
  6.8.3 android wheels are cp311 (shiboken DT_NEEDED libpython3.11.so). PyPI/download.qt.io
  confirmed: 6.8.3 android wheels exist ONLY as cp311; 6.12.x offers cp310-abi3 android
  (would match 3.14 without pinning but breaks the frozen "android leg aligned to desktop
  6.8.x" decision). User chose to KEEP 6.8.3 and pin the target to 3.11. Mechanism:
  p4a local-recipe precedence overrides the built-in python3 recipe, but the tool forces
  recipe_dir=deployment/recipes (wiped by cleanup each run, no external hook) — so
  build/make_recipes_local.py generates build/recipes-local/python3 (copy of the live
  clone's recipe, version pinned 3.14.2 -> 3.11.11, + patches), and
  build/patch_pyside_deploy.py patch 2 injects a copy of it into the generated recipe
  dir inside find_recipe_dir. link_version for 3.11 yields libpython3.11.so (no 'm' flag)
  matching shiboken's DT_NEEDED. Rebuild + emulator verification to follow.
- **hostpython3 pinned with python3; injection generalized (2026-12-16):** p4a guards
  `python3 == hostpython3`, so the 3.11.11 pin must cover both recipes; the tool's
  injected copy now copies every subdir of build/recipes-local (python3 +
  hostpython3). Patch-file layouts preserved as-is (python3 uses a patches/ subdir;
  hostpython3 keeps its patch at the recipe root). App functionality unaffected: the
  pin is build-side only (which CPython is compiled into the APK and which host
  CPython runs the build tooling); the app code contract is requires-python >=3.11
  and desktop tests run on 3.12, so 3.11 is the declared baseline; the cp311 wheels
  are ABI-matched to 3.11 (on 3.14 they cannot load at all — the crash that
  motivated the pin).
- **Two root causes closed (2026-12-16):** (a) CI "No jobs were run" emails: ci.yml has
  been invalid since step 8 — the `runner` context is not allowed in job-level `env`
  (actionlint confirms; GitHub rejects the file -> zero jobs; every ci run since
  2026-12-15 failed). Fix: REFRATA_DATA moved to the Tests step env (where `runner`
  is allowed); actionlint clean on ci.yml + release.yml. (b) The 3.11-pin run still
  produced libpython3.14.so: the one-shot fix_injected_block spliced the injected
  block WITHOUT .format(), leaving the literal `Path("{rec}")` in android_config.py
  so override_src.exists() was False and the pinned local recipes were never copied
  into the forced recipe dir. Repaired (real path embedded, py_compile ok); rebuild
  to follow.
- **S0.1 VERIFIED on the x86_64 emulator (2026-12-16): PySide6 + QML runs.** With the
  full chain fixed (spec-order patch + `-c`, python3+hostpython3 pinned to 3.11.11 via
  local-recipe injection, injected path repaired), the debug APK installs, launches
  (pid alive, empty crash buffer) and the QML TV shell renders: dark frozen palette,
  pt-BR literals (`Início`, `Vídeos`, `CONTINUE ASSISTINDO`, `Nada por aqui`,
  `Continuar`, `Reproduzidos recentemente`); engine degrades to the stub player as
  designed (no libVLC on Android yet). Screenshot: build/tv01b-emulator.png (dev-only,
  not committed). Known gaps documented for the next slice, not faked: svg assets not
  bundled (buildozer include_exts lacks svg -> QML Image warnings, icons missing);
  APK built with `--orientation portrait` (TV leg needs landscape); Inter font
  fallback (theme.py graceful degradation). 0.1 exit criterion met; pending user
  approval to close the slice.
- **Orientation fixed and verified on the x86_64 emulator (2026-12-16).** Root cause:
  `buildozer init` seeds buildozer.spec from buildozer's own default.spec
  (`orientation = portrait`) and the deploy tool's BuildozerConfig never overrode
  it; a stale buildozer.spec from previous runs also short-circuited regeneration.
  Fix: patch 3 in patch_pyside_deploy.py forces `app.orientation = landscape`
  (idempotent, marker PATCH(refrata4tv)) + stale spec removed. Evidence: build log
  shows `--orientation landscape`; APK manifest `screenOrientation=0x0`;
  `libpython3.11.so` still present (pin intact); emulator display 1920x1080;
  app renders full landscape TV shell (nav Início/Vídeos/Músicas/A seguir/
  Histórico, pt-BR literals complete); pid alive, empty crash buffer. Screenshot:
  build/tv01d-emulator.png (dev-only). New gap observed: striped/raster artifact
  on the `Continuar` pill button background (also visible in the portrait run) —
  to investigate in the next slice alongside svg bundling.
- **Navigation diagnosis on the emulator (2026-12-16, user-reported: keyboard arrows
  did not navigate).** Programmatic DPAD test (adb input keyevent 20/20/21/23 +
  screencap): screen unchanged, but logcat shows the QML Keys handler DID fire —
  `Home.qml:158 TypeError: Cannot call method 'forceActiveFocus' of null`. Root
  causes (app-side, not emulator, not key delivery): (1) initial focus lands on the
  hero item (Home.qml:42 focus:true) which has no Left/Right handler, so the top
  nav tabs are unreachable by arrows; (2) Down on the hero targets
  shelfRep.itemAt(0), which is null in the empty state ("Nada por aqui ainda" — no
  history), throwing TypeError and leaving focus stuck; (3) empty state has no
  focusable target. Layout gap re-confirmed: striped raster artifact on the
  `Continuar` pill (both orientations) — to investigate (likely the baked glow
  PNG not bundled / swiftshader raster). Fix belongs to the next slice (frontend
  focus-navigation pass for empty states + tab reachability); desktop 53 tests use
  offscreen platform and never exercised key navigation, hence the miss.
- **Slice 0.1 CLOSED with user approval (2026-12-16).** Exit criterion met: PySide6
  + QML runs on the x86_64 emulator (landscape APK verified; full nav + pt-BR
  literals render). User direction: proceed to the next steps without compromising
  final quality, improving the product along the way. User hypothesis (emulator
  device) assessed: navigation failures are app-side (evidence: QML Keys handler
  fired; TypeError in empty state), not device-side; the Continuar pill raster
  artifact may still involve the emulator GPU or the unbundled glow PNG — the fix
  slice investigates both. Next slice: frontend focus-navigation pass (empty-state
  focus targets, tab reachability, initial focus ring), Continuar artifact
  investigation, and key-event tests so offscreen tests exercise navigation.
- **Layout investigation (2026-12-16/17, user-reported clipping on emulator).** Findings:
  (1) clipping (only 5 of 7 tabs, hero right cut) is density-driven: AVD tv_1080p
  renders 1920x1080 px @ 320 dpi -> logical screen 960x540 dp; TvShell forces
  width/height 1920 (QML units = dp on Android) -> 3840 px on a 1920 px screen,
  so only the left half is visible. Desktop harness unaffected (density 1). Proposed
  product fix (pending approval): scale the frozen 1920x1080 canvas to the logical
  screen (scale = min(w/1920, h/1080)) with the window filling the screen on Android
  and fixed 1920x1080 on desktop, preserving frozen geometry as the design source.
  (2) missing brand/icons in the user's run: they tested the PREVIOUS apk; the new
  build bundles 40 svg in assets/private.tar (patch 4 verified) and contains the
  focus-nav fixes (tabsFocusRequested + null guard verified in the tar). (3) striped
  raster artifact on the Continuar pill: unresolved; hypotheses are swiftshader
  (emulator GPU) vs real raster; isolation plan after user validation ends: rerun
  with -gpu host and/or brief desktop-window repro. Emulator tests paused at user
  request (validating another app in parallel).
- **Visual parity made a mandatory gate of the fix slice (user decision, 2026-12-17).**
  Density-resistant canvas implemented in TvShell.qml: window fills the logical screen on
  Android (Screen.width/height) and keeps the frozen 1920x1080 on desktop; a 1920x1080
  canvas Item scales by min(w/1920, h/1080) (desktop scale 1:1 -> frozen geometry and
  fidelity baseline unchanged). Offscreen smoke clean; 53 tests green. Parity plan:
  (1) desktop fidelity loop re-run after the change (needs the harness window -> runs
  when the user's parallel validation ends); (2) Android leg: install the new apk, parity
  captures against design/fidelity refs (density-160 AVD for pixel-comparable 1:1, plus
  the 320-dpi AVD to prove the scaled shell renders whole); (3) nav test; (4) stripes
  isolation (-gpu host vs swiftshader).
- **Verification round 3 findings + fixes (2026-12-17).** (a) Canvas scaling works: the
  320-dpi AVD now shows all 7 tabs + hero art panel (clipping gone). (b) Stripes on the
  Continuar pill are an EMULATOR GPU (swiftshader) artifact, not product: the desktop
  raster capture renders the pill clean (build/desktop-focus.png). (c) svg assets are
  bundled (40 in private.tar) but Qt cannot decode them: "Unsupported image format" —
  the qsvg imageformat plugin was not copied; spec local_libs += plugins_imageformats_qsvg
  (wheel ships PySide6/Qt/plugins/imageformats/libplugins_imageformats_qsvg_x86_64.so).
  (d) Android initial focus never landed (ENTER probe: window focused, no CTA handler
  fired): the screen Loader had focus:true and stole the focus chain, so arrows died
  inside screens. Fix: Loader focus:false, Escape handler moved to the canvas Item,
  tabs' Down -> win.focusScreen() (screens may declare focusFirst()), Home seeds the CTA
  via Component.onCompleted (W2 initial-focus-always-visible). Offscreen smoke clean;
  53 tests green. Pending after rebuild: nav test on emulator, parity captures (160-dpi
  AVD ready), stripes re-check on -gpu host, fidelity desktop re-run (ffmpeg missing on
  this machine — window-capture fallback used instead).
- **Verification round 4/5 verdicts (2026-12-18).** (a) svg FIXED and verified on the
  emulator: qsvg imageformat plugin now bundled via the [android] plugins key (the
  recipe splits entries on the first "_" and reads plugins/<cat>/libplugins_..._abi.so;
  local_libs only reads Qt/lib/ and never copied anything) — brand mark, film icon and
  search icon render. (b) Stripes on the Continuar pill = EMULATOR swiftshader artifact:
  -gpu host renders the shell clean (navhost-*.png); real TV GPUs unaffected. (c) Canvas
  density fix verified (all 7 tabs on the 320-dpi AVD). (d) Focus: seeding works
  (trace: onCompleted -> active -> focusScreen -> focusFirst) and QML key wiring works
  (desktop SendKeys fires "tvdbg cta enter"). (e) ANDROID KEY DELIVERY GAP: on the
  emulator no key event fires any QML handler and BACK produces no reaction at all
  (neither Qt consumption nor activity default finish) — the gap is below QML, in
  input delivery to the Qt-for-Android app on this emulator; toolchain/platform level,
  NOT app logic. Real-hardware (TV remote/keyboard) verification deferred to the TV
  test slice; the temporary trace logs are removed in the same commit as this entry.
  (f) Next: aarch64 build for
  the user's real TV (original real-validation path).
- **Target ABI decision (user direction, 2026-12-18): open-source project for Android TV
  in general, not limited to the user's box.** Primary deployed ABI = aarch64 (standard
  across current TV boxes/streams, e.g. Amlogic S905X4-class); x86_64 stays the emulator
  verification leg; armv7a remains a documented option for legacy boxes (deferred, not
  built). dev_build.sh is now ARCH-parameterized (sed sets the spec arch line idempotently
  and picks the matching cached wheel; aarch64 wheels were cached 2026-12-15). The user's
  Kinhank G1 (Amlogic S905X4-J, quad 64-bit Cortex-A55, Android TV 11-14, 4 GB RAM) is one
  aarch64 data point, not a special case: nothing device-specific enters code or docs.
- **aarch64 APK built and statically verified (2026-12-18).** Refrata4TV-0.1-arm64-v8a-
  debug.apk (128.5 MB): 170 lib/arm64-v8a entries incl. libpython3.11.so (pin intact)
  and libplugins_imageformats_qsvg_arm64-v8a.so; manifest screenOrientation=0x0
  (landscape); package org.refrata4tv.refrata4tv. Pending: on-device validation on the
  user's Kinhank G1 (aarch64, Android TV 11-14) via sideload — the real-hardware leg of
  navigation (remote = hardware KeyEvents, the path the emulator's virtual input never
  exercised) and of rendering (Mali-G31, real GPU; swiftshader stripes do not apply).
  Sideload instructions are generic (any aarch64 Android TV), per the open-source target.
- **aarch64 rebuild with launcher icon: built and statically verified (2026-12-18).**
  Root cause of the two failed rebuilds after the repo move: pysidedeploy.spec (machine-local)
  carries absolute paths baked at first generation (project_dir/input_file/recipe_dir/jars_dir);
  the move to C:\Projetos stranded them, so the tool's spec-existence check missed the cwd
  spec, ran `buildozer init`, and died on the post-init check. dev_build.sh now re-anchors
  those four keys to the current directory every run (idempotent sed) and enforces the
  buildozer.spec-absent-at-start invariant (rm -f; a stale/default-template spec is used
  un-customized or trips the init contradiction). Build succeeded after both fixes.
  Static verification of Refrata4TV-0.1-arm64-v8a-debug.apk (129 MB): native-code arm64-v8a
  only; sdkVersion 21 / targetSdkVersion 31; **icon embedded** — res/mipmap/icon.png
  (6817 bytes = make_icon.py brand-symbol output) wired as application-icon and manifest
  android:icon; screenOrientation=0x0 (landscape); V2 signature (Android Debug cert,
  apksigner verify). Copied to C:\Projetos\ for sideload.
  Open question from the previous on-device attempt ("Instalação rejeitada" on the Kinhank
  G1): exact installer message/method still unknown. If the rejection is
  INSTALL_FAILED_NO_MATCHING_ABIS, the box runs a 32-bit userspace and the deferred armv7a
  leg becomes required; otherwise sideload-path (certified ATV) or signature-scheme cause.
- **G1 rejection diagnosed as ABI-level; armv7a leg blocked upstream (2026-12-18).**
  User reported the exact installer message: "Esse aplicativo não é compatível com o seu
  dispositivo" — the ABI-mismatch symptom (INSTALL_FAILED_NO_MATCHING_ABIS class). The
  aarch64 APK ships native-code arm64-v8a only, so the box's userspace does not accept
  64-bit libs. Verified hard constraint: the Qt for Python download server
  (download.qt.io/official_releases/QtForPython) publishes android wheels for aarch64 and
  x86_64 ONLY — no armv7a variant exists for any version (listing checked across 6.8.0-6.10.3
  for pyside6 and shiboken6). The deferred armv7a leg is therefore impossible with the
  official wheel toolchain; it would require a from-source Qt build (separate large slice).
  Public specs confirm the G1 SoC (S905X4-J, Cortex-A55) is 64-bit-capable, but the factory
  Android 11 firmware userspace bitness is unknown from outside. Decisive check pending on
  the device: `adb shell getprop ro.product.cpu.abilist` (and `adb install` to capture the
  exact INSTALL_FAILED_* code) once the user enables ADB debugging. Outcomes: (a) 32-bit
  userspace confirmed -> test device must be 64-bit Android TV (most certified boxes/sticks
  since ~2021 are), armv7a documented as blocked upstream; (b) 64-bit abilist -> the
  rejection has another cause and the adb install error code redirects the investigation.
- **G1 device research + manifest feature check (2026-12-18).** User asked for the exact
  device version from public sources. Consolidated identity: Kinhank G1, model DV8910
  (YEG); SoC Amlogic S905X4-J (sc2) quad Cortex-A55 @ 2.0 GHz (64-bit-capable hardware);
  Mali-G31 MP2; 4 GB RAM / 32 GB eMMC; factory Android 11 ATV (Google-certified, Widevine
  L1, AV1/VP9/H.264/H.265, HDR10+/Dolby Vision); OTA lineage to Android 14 (build UKG,
  2025-03-13). The Android *userspace* bitness (32- vs 64-bit) is NOT documented in any
  public source found (specs, XDA, CoreELEC forums, DeviceAtlas, manuals) — hardware
  64-bit-capability does not imply 64-bit userspace on Amlogic TV firmware. Manifest
  feature check of the arm64 APK rules out feature-based installer rejection: no
  <uses-feature android:required> entries (no touchscreen/camera demands), only
  glEsVersion 0x20000 (GLES 2.0, trivially met by Mali-G31); permissions never block
  install. ABI mismatch remains the only hypothesis consistent with the installer
  message. Decisive on-device checks pending (user side): (a) no-PC route — install a
  CPU-info app (AIDA64/CPU-Z/DevCheck) from the box's Play Store and read the ABI field;
  (b) adb route — `getprop ro.product.cpu.abilist`. Outcome 32-bit: the app cannot run on
  this box with the official wheel toolchain (no armv7a wheels exist upstream); a 64-bit
  Android TV device is required for the hardware leg. Outcome 64-bit: the rejection has a
  different cause; capture the `adb install` INSTALL_FAILED_* code to redirect.
- **G1 confirmation: 32-bit userspace; rejection explained; 32-bit APK blocked upstream
  (2026-12-18).** User read the box ABI on-device (CPU-info app): armeabi-v7a only. The
  arm64-v8a-only APK was therefore correctly rejected (INSTALL_FAILED_NO_MATCHING_ABIS
  class, shown as "Esse aplicativo não é compatível com o seu dispositivo"). Diagnosis
  closed — not an app defect. Hard constraint: Qt for Python publishes no armv7a Android
  wheels for any version (verified on download.qt.io), so a 32-bit APK is impossible with
  the pinned-wheel toolchain; a from-source Qt+PySide6 armv7a build would be a separate
  large slice breaking the pinned reproducibility of the whole S0.1 toolchain (not
  recommended). Scope proposal (pending user approval): Refrata4TV targets 64-bit Android
  TV — aarch64 hardware leg + x86_64 emulator leg; armeabi-v7a-only devices documented as
  unsupported due to the upstream wheel distribution limit. The "armv7a deferred" option
  from the 2026-12-18 ABI decision moves to "blocked upstream". Hardware validation of the
  aarch64 APK (remote navigation, real-GPU rendering) requires a 64-bit Android TV device;
  user-side alternatives noted: another 64-bit box/stick (most certified devices since
  ~2021 are 64-bit userspace — verify with the same CPU-info app), flashing a custom 64-bit
  firmware on the G1 (user-side risk: certification/Widevine loss), or closing the hardware
  leg on documented constraints.
- **armv7a (32-bit) feasibility research — user hard requirement (2026-12-18).** The user
  needs a 32-bit build for the Kinhank G1 (armeabi-v7a-only userspace) and states there is
  no alternative device. Evidence gathered:
  (1) Qt 6.8 officially supports Android armeabi-v7a — Qt 6.8 docs list architectures
  arm64-v8a/x86_64/x86/armeabi-v7a with Clang 17.0.2 / NDK r26b (the project's pinned NDK);
  real-world precedent exists (MerginMaps mobile-sdk builds against /opt/Qt/6.8.3/android_armv7).
  (2) Qt armv7 libraries are obtainable as prebuilts (aqtinstall documents the android_armv7
  target / Qt SDK repository), so Qt itself need not be compiled from source.
  (3) PySide6/shiboken6 bindings for armeabi-v7a DO NOT EXIST anywhere: download.qt.io
  scanned across all versions (aarch64/x86_64 only, zero armv7/armeabi), PyPI (zero android
  wheels for pyside6/shiboken6), no python-for-android recipe, no community build.
  Conclusion: a 32-bit APK requires building the PySide6/shiboken6 bindings FROM SOURCE for
  armeabi-v7a (cross-compile against armv7 Qt libs + NDK r26b + CPython 3.11) and packaging
  via p4a. There is no established recipe; this is a substantial cross-compilation effort
  with a genuine risk of dead ends (Qt ships Android bindings only as wheels via their deploy
  tool). Proposal (pending user approval): a dedicated experimental slice whose FIRST
  checkpoint is a feasibility spike — prove the bindings cross-compile for armeabi-v7a before
  investing in the full pipeline — with an explicit go/no-go. This is a scope/architecture
  change (requisitos: platform target; arquitetura: ABI/toolchain decision), so per the
  working agreement it is treated as a review of the affected stages before implementation.
- **Scope revision registered: 32-bit (armeabi-v7a) Android TV support (2026-12-18).** User hard
  requirement (Kinhank G1 is armeabi-v7a-only userspace; no alternative device). Treated as a review
  of the affected stages per the working agreement. Changes: **ADR-0006** created
  (docs/adr/0006-armv7a-32bit-support.md) — decision to pursue armeabi-v7a via Qt armv7 prebuilts
  (aqt) + from-source PySide6/shiboken6 bindings cross-compile + p4a, **gated by a feasibility
  spike**; `docs/01-requisitos.md` §1 (platform) + RNF-07 now list arm64-v8a + armeabi-v7a;
  `docs/03-arquitetura.md` §1.1 (CPU architecture), §7 (new slice **S0.2 · 32-bit armv7a**),
  §9 (R-1 note) and §10 (ADR list) updated. **Next: execute the S0.2 feasibility spike** — prove
  shiboken6 (host tool + target runtime) and one PySide6 module (QtCore) cross-compile for
  armeabi-v7a (NDK r26b, CPython 3.11) before investing in the full pipeline; go/no-go with
  evidence. If the spike fails, 32-bit stays unsupported and the target remains 64-bit.
- **S0.2 spike executed — GO confirmed, armv7a build running (2026-12-18).** The established
  path was found and the environment fully staged:
  - **Qt `tools/cross_compile_android`** (in pyside-setup v6.8.3) supports `armv7a` as a
    first-class platform and builds an **android_armv7a wheel** via `setup.py bdist_wheel`
    (--qt-target-path=Qt/android_armv7, --qt-host-path=Qt/gcc_64, --python-target-path=cross-
    compiled CPython 3.11). It cross-compiles CPython itself for armv7 (resolves the Step-A
    pyconfig/LONG_BIT constraint found earlier).
  - Verified: Qt 6.8.3 `android_armv7` libs are real 32-bit ARM ELF (`libQt6Core_armeabi-v7a.so`,
    API 28, NDK r26b); host Qt `gcc_64` installed (moc/rcc in libexec); NDK r26b + SDK reused;
    **android-30 platform installed** (SDK now 30/31/34/35); dedicated build venv (Python 3.11.18
    + GitPython/Jinja2/MarkupSafe 2.0.1/tqdm/numpy/setuptools 72.1.0/wheel/build/distro/patchelf).
  - **api-level chosen = 30** (the G1's Android 11 factory floor) so the binary covers any G1
    regardless of OTA state — zero rework. (User was asked the exact Android version; 30 is safe
    for all.)
  - NDK r26b cross-compile → 32-bit ARM ELF proven independently (Step A). The full armv7a
    cross-compile (CPython + PySide6 wheel) is **running in background** (~1h; log
    build/armv7-xcompile.log; CPython clone in progress). **Go/no-go pending build completion**:
    GO → feed the armv7a wheel into the deploy tool for the 32-bit APK; NO-GO → report the
    blocking error with evidence and stop.
- **S0.2 build blocker resolved: host libclang for shiboken6, without sudo (2026-12-18).** The
  first armv7a cross-compile attempts failed at the shiboken6 host configure:
  `find_package(Clang CONFIG REQUIRED)` — the host had no clang/LLVM dev files (conda-forge
  ships no ClangConfig.cmake; Ubuntu clang packages ship no cmake config either). Fix, fully
  autonomous (no root): (1) micromamba + conda-forge env tried first (clang 23.1.7, no config);
  (2) final path — `apt-get download` of the `libclang-dev` closure (7 debs, 39.5 MB) +
  `dpkg-deb -x` into `/home/dev/spike/llvm-sysroot` (clang-c headers + libclang-21.so.21, no
  unresolved deps); (3) minimal `ClangConfig.cmake` shim (build-env glue, kept at
  `build/clang_config_shim.cmake`) providing exactly the shiboken contract: imported target
  `libclang` (RELEASE location) + `CLANG_INCLUDE_DIRS` + `Clang_VERSION`; (4) proven with a real
  cmake test project: find_package + property reads + compile/link/run against libclang C API —
  all green. `spike_xcompile_armv7.sh` now exports `LLVM_INSTALL_DIR` to the sysroot and drops
  stale cmake caches; **build relaunched in background** (CPython armv7 cached).
- **S0.2 armv7a build: first target wheel produced; two more blockers fixed (2026-12-18).**
  With the libclang shim in place the tool got much further:
  - **shiboken6-generator host build passed** (62s) — the Clang fix works end-to-end.
  - **`shiboken6-6.8.3-cp311-cp311-android_armv7a.whl` produced** (first 32-bit target wheel;
    the tool builds shiboken6 + generator + PySide6 in one `bdist_wheel` run).
  - Blocker: the `target_qt_info` probe (queries the target Qt prefix) failed because a
    cross-build Qt requires `QT_HOST_PATH` and the probe only passes the toolchain. Qt's
    precedence is cache -> **env** -> initial, so `spike_xcompile_armv7.sh` now exports
    `QT_HOST_PATH=/home/dev/Qt/6.8.3/gcc_64` (clean, no source changes).
  - Blocker: PySide6 binding generation (QtOpenGL/QtGui/QtWidgets/QtDesigner/QtQuick) failed
    parsing `QtGui/qopengl.h` — `GLES2/gl2.h` not found. The official Linux flow expects host
    `libgles2-mesa-dev`; the NDK's Khronos headers live in its toolchain sysroot. Fix (surgical,
    documented in-script): symlink stub `android-gles-include/{GLES2,GLES3,EGL,KHR}` -> NDK
    sysroot dirs, injected via `SHIBOKEN_GENERATOR_EXTRA_FLAGS` =
    `--clang-options=-isystem<stub>` (ApiExtractor pass-through, confirmed at
    apiextractor.cpp:368) — patched into the generated toolchain **and** the tool template
    (marker `PATCH(refrata4tv)`). Build relaunched (ninja incremental; PySide6 cross-compile of
    all modules is the long leg).
- **S0.2 spike: GO — armv7a wheels produced and verified (2026-12-18).** The cross-compile
  finished (exit 0) after the three environment fixes above (libclang shim, `QT_HOST_PATH`
  env, NDK GLES stub via `SHIBOKEN_GENERATOR_EXTRA_FLAGS`). Static verification of
  `pyside-setup/dist/`:
  - `shiboken6-6.8.3-cp311-cp311-android_armv7a.whl` (180K): `Shiboken.abi3.so` +
    `libshiboken6.abi3.so` = ELF 32-bit LE ARM ✓; tag `cp311-cp311-android_armv7a` ✓.
  - `PySide6-6.8.3-cp311-cp311-android_armv7a.whl` (36M, 149 native .so): `QtCore/QtGui.abi3.so`
    = ELF 32-bit ARM ✓; bundled Qt libs suffixed `_armeabi-v7a` ✓; QML plugin
    `_armeabi-v7a` ✓.
  - Wheels copied to `/home/dev/android-wheels/` (names match `dev_build.sh` ARCH=armv7a);
    deploy tool `platform_map` accepts `armv7a` -> `armeabi-v7a` (deploy_lib/android/__init__.py).
  - **armeabi-v7a debug APK build launched in background** (`build/run_armv7_apk.sh` ->
    parameterized `dev_build.sh`; log `build/armv7-apk.log`). Next: static APK verification
    (native-code armeabi-v7a, icon, landscape, signature), copy to `C:\Projetos\`, G1 sideload
    instructions, then resume the parity/fidelity gates.
- **S0.2 armv7a: Qt Multimedia discovered and merged into the Qt install (2026-12-18).** The
  APK build failed in the PySide6 recipe: it copies `QtMultimedia.abi3.so` unconditionally, but
  the cross-compiled wheel lacked it — the aqt android_armv7 install ships a fixed 5-package set
  (qtbase, qtsvg, qtdeclarative, qttools, qttranslations; no addons). Root-caused via the aqt
  dry-run: android 6.8.3 lives under `all_os/android/qt6_683/qt6_683_armv7/`, and
  **`qt.qt6.683.addons.qtmultimedia.android_armv7` exists** (aqt `-m qtmultimedia --noarchives`
  fetches it; 16s). Gotchas recorded: aqt extracts to `<cwd>/<version>/<arch>` (the first run
  left a stray `6.8.3/` at the repo root — merged into `/home/dev/Qt/6.8.3/android_armv7` with
  `cp -a` and removed; `aqtinstall.log` cleaned); aqt's `-b/--base` is the *mirror* base URL,
  not the install dir (run aqt with cwd=/home/dev/Qt). Merged content verified:
  `libQt6Multimedia_armeabi-v7a.so` = ELF 32-bit ARM (Android 28, NDK r26b); cmake configs
  `Qt6Multimedia` + `Qt6MultimediaWidgets`; plugins `androidmediaplugin` + `ffmpegmediaplugin`;
  `qml/QtMultimedia`; `jar/Qt6AndroidMultimedia.jar`. Cross-compile relaunched — the wheel should
  now include QtMultimedia(+Widgets), satisfying the recipe and the app's hard QtMultimedia
  import (engine.py) and the TV QML VideoPipeline (lazy). Product note: Android playback still
  uses the stub player (no libVLC bundled in any APK yet); Multimedia restores UI/feature parity
  (AI-subtitles module import, player overlay pipeline).
- **S0.2 armv7a APK: Python-version mismatch root-caused + patch fixed (2026-12-22).** The
  armeabi-v7a APK built, but static verification found it packaged **CPython 3.14**
  (`libpython3.14.so` + `_python_bundle/*.cpython-314-*`), while the cp311 wheels' modules
  carry `DT_NEEDED libpython3.11.so` (verified on `QtCore.abi3.so`) -> the app would fail at
  import on device. Root cause: patch 2 (recipes-local injection into the tool's
  `android_config.py`) bakes an absolute path at application time; the repo move
  (husk -> `C:\Projetos`) left a stale `/mnt/c/Users/caiqu/...` path, the `PATCH(refrata4tv)`
  marker made the patch skip re-application, and `override_src.exists()` silently failed ->
  p4a built its built-in CPython 3.14.2 (log: `Downloading hostpython3 ... v3.14.2.tar.gz`).
  The pinned `build/recipes-local` (3.11.11) was correct all along. Fix:
  `patch_pyside_deploy.py` now refreshes the injected path on every run
  (`fix_recipe_override_path` + `AND_PATH_RE`; move-proof) — verified refreshed to
  `/mnt/c/Projetos/Refrata4TV/build/recipes-local`. Also verified good: the QtMultimedia QML
  plugin (`quickmultimediaplugin_armeabi-v7a.so` + `qmldir`) is packaged inside the pybundle
  site-packages (parity with the other ABIs); `lib/armeabi-v7a/` only, 96 ELF32-ARM .so,
  minSdk 21 / target 31, icon + landscape + qsvg + Multimedia libs all present. **APK rebuild
  relaunched** (CPython 3.11.11 armeabi-v7a cross-compile — the long leg; hostpython3 3.11.11
  too). Next after rebuild: re-verify (`libpython3.11.so` present, NEEDED satisfied), copy to
  `C:\Projetos\`, G1 sideload instructions.
- **Rebuild verified + first real-device report on the G1 (2026-12-22).** Rebuild clean:
  `libpython3.11.so` present, `QtCore.abi3.so`/`libshiboken6.abi3.so` NEEDED satisfied,
  pybundle = 58 `cpython-311` entries / 0 `cpython-314`, QtMultimedia QML plugin inside the
  bundle; APK copied to `<projects-root>\` for sideload. The user installed it on the G1 and
  the app **starts and renders the UI** — the 3.11 pin works at runtime (the previous APK could
  not launch at all). User report (4 issues): (1) navigation slow; (2) D-pad arrows do not
  navigate page items; (3) no focus visibility (cannot tell which component is selected);
  (4) Ajustes screen empty. Triage: (4) is **by design** — `Settings.qml` is the documented S4
  placeholder ("Tabs e cards ... chegam com a fatia S4"); scope gap, not a regression —
  implementing Ajustes proposed as a frontend slice, pending user approval. (1)-(3) under
  `sdlc-debug` (no fix without reproduction): H1 key events never reach QML on the device
  (same class as the emulator gap, round 4e — below QML); H2 focus never seeded on the device
  (no activeFocus -> arrows have no handler AND no ring: both symptoms at once; the seeding
  chain works on the emulator per the round 4d trace); H3 intermittent delivery (the user
  reached Ajustes somehow — question asked). Device data needed: ADB access (logcat + getevent
  while pressing keys) or precise answers. **Manifest gaps found via aapt (real packaging
  defects for the TV target, fix proposed after reproduction):** no `LEANBACK_LAUNCHER`
  category (app absent from the TV home/launcher), no `android:banner`, `uses-feature`
  camera/bluetooth without `required="false"` (implied features wrong for TV), activity is the
  p4a default `org.kivy.android.PythonActivity`. No continuous animations on the main screens
  (equalizer/spinner run only in player stages) — the slowness hypothesis is not animation
  load; needs device measurement.
- **Navigation triage continues — BACK behavior explained by p4a bootstrap code (2026-12-22).**
  User answers: installed via LocalSend (no USB adb); BACK closes the app only on the second
  press. The qt-bootstrap `PythonActivity.java` (verified in the build tree) implements exactly
  double-back-to-close: first BACK within the session shows an English toast ("Click again to
  close the app") and consumes the event; a second BACK within 2s passes through to
  `QtActivity.onKeyDown`. This matches the user report precisely and proves key events DO reach
  the activity; non-BACK keys are forwarded to `super.onKeyDown` (Qt's QtActivity -> Qt native).
  So H1 ("keys never arrive") is weakened; the navigation failure is downstream of the activity:
  H-A = DPAD keys reach QML but no item holds activeFocus on the device (focus-seed chain fails
  there -> arrows have no handler AND no ring: explains symptoms 2+3 together); H-B = QtActivity
  receives keys but does not forward them into the QML scene (platform-level, as the emulator
  round-4e gap). Discriminating A vs B needs device data. User direction: navigation first
  (Ajustes implementation deferred). Requested from the user: enable ADB on the G1 (network adb
  -> `adb connect <box-ip>:5555` for logcat/getevent/focus inspection, no rebuild) OR fallback
  plan B = diagnostic-overlay APK (on-screen win.active/focus/last-key readout, LocalSend
  install, full rebuild since the tool wipes .buildozer at run start). Also noted: the p4a
  double-back toast is English (not localized) — cosmetic, packaging slice later.
- **User chose option 2 (no adb): diagnostic APK build (2026-12-22).** Instrumentation
  (all blocks marked `DIAG(2026-12-22)`, single switch `TvShell.diagnostics`, removal plan
  in each header comment): (1) on-screen overlay panel (bottom-left, z 100) reporting
  `win.active` + activation count + focus-seed count + current focus identity (objectName of
  tab/cta/card via reporters) + key counter/last key + window geometry/scale/platform;
  (2) `Keys.onPressed` catch-all on the canvas — Qt Quick ignores key events entirely when no
  item holds activeFocus (verified against Qt 6 docs + QQuickDeliveryAgent::deliverKeyEvent
  source), so a rising counter proves delivery while something is focused; (3) `diagReseed`
  Timer experiment — re-seeds focus every 400ms while nothing holds it: discriminates
  "seed-chain timing failure" (focus lands, keys flow) vs "forceActiveFocus never lands on
  this device" (seed grows, focus stays null) vs "window never activates" (ativações stays 0);
  doubles as the candidate fix direction; (4) `_Diag` QObject context property in tvshell.py
  (keyCount/lastKey/focusNote/hasFocus/seedCount + note* slots).
  **Verification finding (fixed before the build):** a temporary object passed to
  `QQmlContext.setContextProperty` is GC'd right after the call (repro evidence: property gone
  from the context, bindings see null) — the documented contract is "the context holds the
  property, not a Python reference"; the first `_Diag()` wiring was a temporary -> fixed with
  an `engine._diag` keep-alive anchor (callers hold the engine). Offscreen smoke (deploy venv,
  python3.11 + PySide6 6.8.3): clean load, context readback non-null, diag slots work, reseed
  timer + activation chain fire (seedCount 1->2), zero QML errors. Note: the repo `.venv` is
  absent (missing since ~2026-12-20); the smoke ran on the WSL deploy venv instead — the 53-test
  suite was not run (logic-level tests unaffected by these QML/context changes; venv recreation
  pending). **armv7a diagnostic APK rebuild running** (`build/armv7-apk-diag.log`); after it:
  static verify, copy to `<projects-root>\Refrata4TV-0.1-armeabi-v7a-DIAG.apk`, user installs
  via LocalSend and reports the overlay readout (or a photo) after pressing D-pad keys.
- **DIAG armv7a APK built + statically verified (2026-12-22).** `Refrata4TV-0.1-armeabi-v7a-
  debug.apk` (97.7 MB, exit 0): `lib/armeabi-v7a` only, `libpython3.11.so` present, bundle =
  58 `cpython-311` entries / 0 `cpython-314`, icon + landscape intact. The diag code ships in
  `assets/private.tar` (app private data, not the pybundle): `refrata/ui/tv/TvShell.qml` carries
  10 `DIAG(2026-12-22)` markers, `Home.qml` 2, `refrata/tvshell.pyc` carries the `_Diag`
  symbols (12 hits). Copied to `<projects-root>\Refrata4TV-0.1-armeabi-v7a-DIAG.apk` for
  LocalSend sideload. Pending: user install + overlay readout (ativa/ativações/seed, foco,
  teclas/última) after pressing D-pad -> root-cause confirmation -> definitive fix build
  (diagnostics removed, regression test added).
- **On-device analysis via adb (2026-12-22, user authorized full access): root causes
  confirmed for all four reported symptoms.** The box became reachable over network adb
  (`10.0.0.195:5555`, model G1/YEG, Android 14 SDK 34, abilist armeabi-v7a only, display
  physical 3840x2160 / override 1920x1080 / density 320 -> logical 960x540, canvasScale 0.50 —
  matching the overlay readout). Evidence collected on-device (screencaps + logcat + injected
  `input keyevent`):
  - **Cold start:** first launch after install ~70s (pybundle extracted file-by-file on every
    install; logcat `extracting _python_bundle` spam); relaunch after force-stop = **7.0s to UI,
    0 extraction lines** (bundle persists in app-private storage). Both exceed RNF-01 (<=3s);
    the 70s is a one-time-per-install cost, the ~7s is the steady-state gap.
  - **Navigation (tab level) WORKS with D-pad keycodes:** injected KEYCODE_DPAD_UP moved focus
    home-cta -> tab-0; DPAD_RIGHT -> tab-1; DPAD_CENTER switched the screen (overlay `foco:
    tab-1 tela: Videos.qml`, Videos screen rendered). So key delivery to focused items is fine
    on real hardware; the earlier emulator "delivery gap" does not apply here.
  - **In-page navigation is structurally dead — root cause:** only `Home.qml` declares
    `focusFirst()`; Videos/Music/Queue/History/Streams have focusable items + key handlers but
    **no focus entry point**. On tab switch the shell's `focusScreen()` falls back to
    `forceActiveFocus()` on the screen **root item** (inert: no Keys handlers, no focus ring) —
    overlay confirmed `foco: null tela: Videos.qml` with the reseed timer spinning
    (`seed: 7`) and never landing inside the screen. Arrows inside a page therefore do nothing
    and nothing is highlighted: symptoms "botões de navegação não funcionais" + "não consigo se
    situar" both explained. (Home's shelf is empty on a fresh install — no library — so its
    Down handler also has no target: same user-visible "arrows dead".)
  - **Focus visibility weak by construction:** the focus ring is a 3-canvas-px border at
    canvasScale 0.50 -> 1.5 physical px, plus a 1.03 scale bump; on the inert root there is no
    ring at all. Screencaps confirm no perceptible highlight.
  - **Ajustes empty:** the documented S4 placeholder (confirmed on-device: title + "chegam com
    a fatia S4" line).
  - Diag-build artifact noted: the canvas `Keys.onPressed` catch-all never counts (`teclas: 0`)
    because specific key handlers on focused items accept the event first (propagation stops) —
    the counter design was flawed; focus movement itself proved delivery. Diag overlay/code is
    temporary and will be removed with the fix build.
  - Other on-device observations: `FT_New_Face failed` x2 (Inter font not bundled — known
    packaging gap, graceful fallback), stub player as expected (no libVLC), BACK double-press
    toast (p4a) confirmed earlier.
  **Fix plan proposed (frontend slice, pending user approval):** (W-FIX-1) `focusFirst()` on
  every screen + shell fallback that focuses the first focusable descendant instead of the inert
  root; (W-FIX-2) stronger focus indicator readable at 0.5 scale (RN-04: visual change needs
  supervised unlock — question to user); (W-FIX-3) startup budget work toward RNF-01 (separate
  slice); (W-FIX-4) Ajustes screen implementation (S4 slice). Validation path: rebuild with the
  diag overlay kept, verify on-device via adb injection (screencap readout), then remove diag and
  ship the clean build.
- **Fix slice implemented + verified offscreen; armv7a DIAG rebuild running (2026-12-22, user
  approval "Siga com todos os fix").** (W-FIX-1) `focusFirst()` added to Videos (first sort
  chip), Music (dock prev), Queue (shuffle), History (first row, else clear), Streams (URL
  field); the shell `focusScreen()` fallback now focuses the first focusable descendant in
  declaration order instead of the inert screen root; focus is seeded as soon as a screen loads
  (`onLoaded` + `Qt.callLater`) and the diag focus state resets on tab change (a destroyed
  focused item never emits `activeFocusChanged(false)`, so `hasFocus` went stale and the reseed
  timer stopped). Offscreen smoke over all 7 tabs reports the focus leaf per screen:
  `home-cta` / `sort-0` / `dock-prev` / `queue-shuffle` / `hist-clear` (empty history) /
  `streams-url`; Ajustes reports anonymous focus (S4 placeholder has no focusable controls —
  W-FIX-4). Platform facts recorded while verifying: QML `Item.activeFocus` reads as
  "self or descendants" in traversals (the report uses a deepest-collector); Repeater delegates
  are QObject children of the repeater's parent item (reachable via `.children`); Qt names the
  `ApplicationWindow` content item after the QML file (`QQuickContentItem name='TvShell'`) —
  internal naming, not app code. (W-FIX-2) all 34 focus rings 3 → 6 canvas px across the 9 tv
  QML files (3 physical px at canvasScale 0.50 vs the imperceptible 1.5 before); contrast
  computed by script (`build/contrast_fix2.py`): accent ring 5.42–7.47:1 PASS ≥3:1 on every
  surface, note glyph 3.04–3.63:1 PASS, white-on-accent CTA ring 2.39:1 = the frozen on-accent
  flag (not changed — RN-04). (History) `ViewSection.FirstItem` does not exist in Qt 6.8 (the
  binding failed silently; reproduced in isolation) → `ViewSection.FullString`, one section per
  day. (Music note) a carousel cover without artwork now shows the traditional beamed-note line
  art (`note28.svg`, same family as the hero `filmframe.svg`) instead of an empty square; shelf/
  dock/queue already carried it. **armv7a DIAG APK rebuild launched** (full cross-compile; the
  tool wipes `.buildozer` at run start).
- **Figma × frontend end-to-end audit (2026-12-22, user: "utilize todas as skills de
  ui-ux/figma, para garantir que nada seja ignorado").** Skills: `sdlc-ux-ui`,
  `sdlc-ux-heuristics`, `sdlc-ux-ui-states`, `sdlc-ux-a11y-check`, `sdlc-frontend` + Figma MCP
  read-only. Report: `docs/09-figma-frontend-audit.md`. Audit 1 (design side): live Figma
  (file `wh52BNYV7Z7gChOkzSweRf`, page `03 · Telas`) × frozen baseline — 22 frames sampled
  pixel-diff 0.000% + MD5 spot-identical → **zero drift; the freeze is still the truth**.
  Audit 2 (implementation side): offscreen canvas `grabToImage` renders per tab × frozen with
  the DIAG overlay masked; chrome geometry visually confirmed on 02/05; the mean-error numbers
  are dominated by non-layout factors (Inter not bundled → fallback glyphs, empty library vs
  mock content, approved ring) and are documented as such; no layout regression from the W-FIX
  edits. Findings by severity: sev-3 History search static, Streams recents hardcoded, Ajustes
  placeholder (planned W-FIX-4); sev-2 frame-20 card states missing, blank empty queue, Inter
  not bundled, inert top-bar search (S4); sev-1 focus glow not implemented (design hint; frozen
  PNG shows no clear glow), queue sub raw path, p4a BACK toast English. a11y gates re-computed
  by script (ring/note/text pass; white-on-accent = frozen flag). Open: on-device verification
  of the fix APK, DIAG removal + clean build, W-FIX-3, W-FIX-4, packaging slice (Inter,
  manifest), supervised decisions (on-accent ink, glow, frame-20 states).
- **On-device verification of the FIX APK + the real focus-ring root cause (2026-12-22/23).**
  The armv7a FIX APK was statically verified (ABI armeabi-v7a only; `libpython3.11.so` present;
  bundle inner magic `a70d0d0a` = CPython 3.11; 56 `cpython-311` extension modules inside
  `libpybundle.so`; qsvg + Multimedia plugins; W-FIX/DIAG markers in the bundled QML; manifest
  sdk 21 / target 31 / icon / p4a activity; signature ok) and installed on the G1 via adb.
  First launch after install re-extracts the bundle (~70 s, known one-time-per-install cost).
  The first screencap caught the box's daydream (`DreamActivity` holding focus) — wake +
  `svc power stayon` fixed the capture. On-device readout with the diag overlay: `foco:
  home-cta` (the seed lands on hardware) and injected `DPAD_UP` moved focus to `tab-0` —
  tab-level navigation works on the real remote path. **New root cause for "no focus
  visibility": every focus ring binding `activeFocus ? N : 0` lives inside the ring's own
  Rectangle, where the unqualified `activeFocus` resolves to the ring's property (always
  false — a non-focusable child) — the rings never rendered on any platform; the 1.5 physical
  px width was a secondary factor.** Fix: all 34 rings now read `parent.activeFocus` (each
  ring is a direct child of its focusable control — verified per site); offscreen re-verification
  shows the white CTA ring and the accent tab ring rendering at 3x/4x zoom crops. The bundle
  lives inside `libpybundle.so` (gzip of a tar) — verification scripts updated accordingly.
  armv7a rebuild with the ring fix launched; on-device ring re-check after it.
  Device screenshot evidence (`build/figma_audit/device-fix-04-videos.png`, old APK): the diag
  overlay reads `foco: sort-0 · tela: Videos.qml` — focusFirst seed and tab navigation work on
  hardware — yet **no ring renders around the focused "Recentes" chip**, confirming the binding
  root cause visually on the G1.
- **On-device ring verification GREEN + DIAG removal (2026-12-23).** The armv7a rebuild with the
  `parent.activeFocus` ring fix was statically verified inside the APK (34/34 ring bindings read
  `parent.activeFocus`, zero bare reads, per-file counts 1/2/4/4/4/2/3/3/11) and installed on the
  G1. Device captures (`build/figma_audit/ring-device-03-home-now.png`, `-03-cta-zoom.png`,
  `-04-tab.png`): the white CTA ring renders (4x zoom crop), injected `DPAD_UP` moves focus to
  `tab-0` and the accent ring renders around the tab while the CTA ring clears — the original
  "no focus visibility" complaint is closed on hardware. With the cause confirmed, the temporary
  overlay was removed: every `DIAG(2026-12-22)` block in `ui/tv/*.qml`, the `_Diag` class and its
  context property in `tvshell.py` (commit `927fbdb`); `objectName` focus anchors kept and relabeled
  as regression anchors. Hardened `musicStage` against a null `player` during teardown.
  New regression suite `tests/test_tv_focus_model.py` (12 tests): ring bindings must read a
  qualified `activeFocus` (bare read = the 2026-12-23 bug class), the 34-ring family locked,
  `focusFirst()` declared per screen, no DIAG markers left. Suite now **65 passed**; ruff gate
  scope (`tests/` + `theme.py`) clean; compileall clean. pytest 9.2.0 + ruff installed into the
  WSL deploy venv to restore the gates (repo `.venv` still absent).
  Offscreen focus smoke rewritten without `_diag` (`build/spike_focus_smoke.py`): it initially
  reported "nothing holds focus" — root cause was a traversal bug in the smoke itself (the
  per-iteration result clobbered the holder it had just recorded), not in the shell; the seed
  lands on every tab once the collector takes the deepest holder. The smoke is pathologically
  slow across the 9p mount and tab 6 (Ajustes) is anonymous by design; it is kept as a dev aid —
  the gates are on-device + pytest. Clean armv7a rebuild (DIAG-free, 97,744,096 bytes) statically
  verified (zero DIAG markers in QML, `_Diag` gone from `tvshell.pyc`, 34 `parent.activeFocus`
  rings, `focusFirst` on all six screens, `note28` in the carousel) and verified on-device:
  rings render with **no overlay** (`build/figma_audit/ring-clean-01-home.png`,
  `ring-clean-02-tab.png`); copied to `<projects-root>\Refrata4TV-0.1-armeabi-v7a-clean.apk`.
  Note: the adb daemon had died mid-session and the G1 dropped off the device list —
  `adb connect 10.0.0.195:5555` restored it. New finding (audit §3): the frozen frames bake in
  Portuguese design-handoff notes at the canvas bottom; `Home.qml` mirrored a paraphrase of one
  as a rendered hint line at (80,1010), which reads as stray debug text on the device — removal
  is an RN-04 supervised decision (recommendation: remove); user decision pending.
- **RN-04 unlock granted + hint line removed + teardown guards (2026-12-23).** The user approved
  removing the dev-facing focus hint line from `Home.qml` (the frozen frames' bottom note is a
  design-handoff annotation, not product copy); a NOTE comment records the deviation and forbids
  re-adding it. The change rides the next armv7a rebuild or the W-FIX-3 slice (no dedicated
  rebuild). Offscreen parse check also exposed two shutdown TypeErrors (bindings re-evaluating
  after context teardown): `TvShell.musicStage` (`player.currentPath`) and `Home.hist`
  (`settings.history`) — both guarded. Gates re-run: 65 tests green, ruff gate scope clean,
  compileall clean.
- **W-FIX-3 startup budget measured + first cut landed (2026-12-23).** New on-device probe
  (`build/spike_startup_probe.ps1`, dev-only): logcat phase markers (python init / shell setup /
  last pre-load print) + screencap poll for the first frame. Steady cold start on the G1:
  **2.62 / 5.21 / 3.94 s** over 3 runs vs RNF-01 ≤3 s — phase split: python init 0.1 s,
  PySide6 import + shell setup 1.6–3.7 s, QML load + first frame 0.9–2.2 s; the ~70 s first
  launch is the one-time p4a bundle extraction per install (not a per-start cost). The budget
  straddles the target on this SoC; attribution recorded in `docs/06-testes.md` (RNF-01 row
  PARTIAL). First controllable cut: `tvshell._application_class()` — Android now runs on
  `QGuiApplication`, keeping `QtWidgets` (libQt6Widgets + plugin registration) off the
  cold-start path; desktop keeps `QApplication` (2026-12-15 finding). Locked by
  `tests/test_tv_startup.py` (4 tests; suite now 69 green). The Android branch must be
  re-verified on-device with this slice's rebuild (focus seed, rings, shelf bindings); revert
  to `QApplication` on Android if it regresses. Unverified lever: QML disk cache (run-as is
  blocked on the box, `/mnt` ownership) — recorded, not assumed.
- **W-FIX-3 verified on-device (2026-12-23).** armv7a rebuild (10:54) statically verified (hint
  line gone from the bundle QML, `_application_class` + `QGuiApplication` present in
  `tvshell.pyc`, 34 rings, no DIAG) and installed on the G1. Probe re-measured with the new
  branch: **3.67 / 3.09 / 2.99 s** steady cold start (median 3.09 vs 3.94 on the
  `QApplication` baseline; shell setup 1.45–1.56 s vs 1.6–3.7 s — the cut removed the
  QtWidgets load and its variance). The `QGuiApplication` branch is functionally green on
  hardware: focus seed on the CTA, white ring, `DPAD_UP` → accent tab ring, hint line absent
  (`ring-wfix3-01-home.png`, `ring-wfix3-02-tab.png`). RNF-01 stays PARTIAL: the residual is
  native bootstrap + QML compile, not app logic. APK copied to
  `<projects-root>\Refrata4TV-0.1-armeabi-v7a-clean.apk`.
- **W-FIX-4a search overlay landed (2026-12-23, commits `1d33800` + `6bc2bca`).** The top-bar
  lupa is now a 56px focusable button (`top-search`, accent icon + 2px outline while open,
  reachable by D-pad: last tab RIGHT hands over, lupa LEFT returns, DOWN enters the page);
  `Search.qml` renders frames 22/23 at frozen geometry (field @(80,140) 1760x64 r32, group
  headers + 72px rows with thumb/titulo/meta/direita, accent row ring, frame-23 empty state with
  the 64px accent lupa and centered title/sub). Data: `Library.findByTitle` slot (case/accent
  folding shared with history; **not** named `search` — `__init__` binds `self.search` to the
  MediaFilter proxy, so a slot of that name is shadowed and QML calls fail with
  "'MediaFilter' object is not callable"; locked by `tests/test_library_search.py`).
  `library.py` no longer hard-imports vlc (optional import + guarded thumbnailer + lazy
  `FrameRenderer`), so the library scans and searches on devices without libVLC — previously the
  whole library context was None on the G1. Offscreen smoke (`build/spike_search_smoke.py`,
  dev-only) is green end to end: field takes focus on open, "zzqxq" shows the frame-23 empty
  state, a seeded history row shows "Histórico · 1 resultado · Interstellar", Escape closes and
  re-seeds `home-cta`. Ring-family lock moved 34 → 35 (result-row ring). Suite 71 green; ruff
  gate scope clean. On-device verification of the overlay rides the next armv7a rebuild; the
  lupa-reachability fix (`6bc2bca`) may miss that rebuild's pack — static-verify the APK for it
  and rebuild if absent.
- **W-FIX-4b Ajustes screen landed (2026-12-23, commit `de38f13`).** `Settings.qml` replicates
  frames 09–15 at frozen geometry (eyebrow @(80,150), title @(80,186) 56, sub @(80,262), icon
  pill tabs @(80,306) h72 gap 12, 2-column cards x80/w1150 + x1280/w560 gap 30 r32, row pitch
  90, controls right edge cardW−70); geometry extracted via Figma `get_metadata` (frames
  `12:228`, `71:114`, `71:198`, `71:293`, `71:389`, `71:476`, `71:562`) and curated in
  `build/wfix4b_geometry.json`. **Policy (user-approved 2026-12-23):** rows without a TV backend
  (Chromecast, codecs, seek, EQ, subtitle style, metadata/cache, telemetry/updates, storage
  backup) render frozen with a dimmed (opacity 0.4) non-focusable control + helper
  "Indisponível nesta versão"; wired rows are `settings.resume`, `settings.hwdec` and the accent
  swatches (`settings.accent`). D-pad model: pills LEFT/RIGHT, DOWN into the left column; rows
  vertical per column with LEFT/RIGHT column jump (accent row consumes it for swatches); ring
  family 35 → 37 (pill + row). QML lessons locked by the smoke: `component` declarations need
  UpperCamelCase names and cannot be used as `Component{}` ids for inline instantiation; a
  Repeater delegate's attached `modelData` shadows a same-named property (binding loop) — the
  row/control components take an explicit `row` property; `Item.data` is read-only (renamed the
  data accessor to `tabData()`). Offscreen smoke `build/spike_settings_smoke.py` green with zero
  warnings (seed on active pill, inner tab switch, resume toggle flips `settings.resume`,
  disabled row inert). Suite 71 green; ruff gate scope clean.
- **Packaging slice landed (2026-12-23, commits `35e9d19` + nav-edge `e2d1dd1`).** The
  buildozer.spec is regenerated by the deploy tool every run, so packaging fixes go through
  idempotent artifact patches (`build/patch_p4a_bootstrap.py`, wired into `dev_build.sh`,
  same precedent as `patch_pyside_deploy.py`): (1) `deploy_lib/android/buildozer.py`
  include_exts append gains `ttf,json` so the bundled Inter/Fluent fonts and locale json
  stage into the APK private dir (the `stage_android_src.py` known-gap); (2) the bootstrap
  back-toast in `PythonActivity.java` is pt-BR ("Pressione novamente para fechar o app",
  audit §5 BACK·toast); (3) `AndroidManifest.tmpl.xml` gains LEANBACK_LAUNCHER,
  touchscreen `uses-feature required=false` and the `android.app.banner` meta-data; (4) the
  320x180 banner (`packaging/android-deploy/banner.png`, generated by `build/make_banner.py`
  with offscreen Qt — shapes only, no font dependency) is seeded into the bootstrap res and
  the dists res `drawable-xhdpi/app_banner.png`. Focus edges fixed in the same window:
  Ajustes pill UP hands focus to the top bar (last tab; lupa one RIGHT away) and the first
  enabled row UP returns to the active pill — the top bar was unreachable from Ajustes.
  **Not in the running rebuild's pack** (staged before these edits): the nav-edge rides the
  next rebuild; everything else (W-FIX-4a/4b, lupa reachability, packaging) is in it.
  Final armv7a rebuild running; on-device script `build/ondevice_verify_final.ps1`
  captures: Ajustes skeleton + accent/resume rows + toggle flip, top-bar/lupa rings, search
  field + frame-23 empty state + re-seed, and the pt-BR toast.
- **On-device verification harness + two root causes closed (2026-12-23).** First adb
  verification rounds were invalidated by three device-state factors: (a) the box sleeps
  between adb sessions (black captures; `settings put global stay_on_while_plugged_in 1` +
  Wake before every step now mandatory); (b) the tvlauncher task carries a GMS account
  sign-in flow (box not signed in) that steals the foreground whenever the app leaves —
  the harness dismisses it with BACK; (c) transient ANR: a launch that lands mid-re-extract
  blocks the main thread past the 10 s launch window and ActivityManager force-finishes
  the activity; a retry completes the extraction and launches clean (logcat
  `python: tvshell: engine unavailable` = bootstrap reached; no ANR on the retry).
  `build/ondevice_verify_v2.ps1` codifies wake / focus-poll / retry / gate-dismiss; with it
  the app reached the foreground and rendered.
  - **W-FIX-4b renders on hardware**: the V2 capture shows the frozen Ajustes design (7
    icon pills, 2-column cards, accent swatches, toggles, disabled-row helper) and Home
    with the CTA ring; the lupa is on the top bar.
  - **Mojibake root cause (fixed, `1204654`)**: `ui/tv/Settings.qml` shipped cp1252
    double-encoded pt-BR literals (102 sequences — `AparÃªncia`, `ReproduÃ§Ã£o`,
    `PREFERÃŠNCIAS`, em-dash) written through a broken encoding path; the device rendered
    the garbling while ASCII strings stayed clean (V2-02 capture). `build/fix_mojibake.py`
    (dev-only) repairs double-encoded sequences via the cp1252 inverse (2- and 3-char
    windows), leaving clean UTF-8 untouched; bytes verified clean (`Aparência`,
    `PREFERÊNCIAS`, `ativo — avcodec-hw any.`); settings smoke green (tab switch, resume
    toggle wired, disabled row inert) + 71-test suite green.
  - **Packaging propagation blocked, deferred**: the retargeted patch reaches both
    bootstrap trees (`pythonforandroid/bootstraps/qt/build` +
    `build-armeabi-v7a/build/bootstrap_builds/qt`), but the trees gradle compiles are
    re-assembled every build from a pristine source not yet identified (probes 7-13: no
    `.git` in the platform checkout, no `pythonforandroid` package in the venv, no
    templates in deploy_lib). The 18:39 APK carries the fonts/locales (verified in
    `assets/private.tar`) but NOT the toast/LEANBACK/touchscreen/banner edits. Kept as a
    separate slice; `banner.png` + `build/make_banner.py` stay committed and ready.
  - Third armv7a rebuild (mojibake fix + nav-edge `e2d1dd1`) running; after it: static
    verify (clean bytes in the bundled Settings.qml, fonts, `searchHit`, 37 rings) and an
    on-device V2 re-run covering clean pt-BR, Ajustes navigation incl. pill-UP→top bar,
    lupa→search field→frame-23 empty→re-seed, and the BACK toast.
- **Third rebuild verified + on-device verdicts (2026-12-23).** Static: 0 mojibake
  markers and clean `Aparência`/`PREFERÊNCIAS` in the bundled Settings.qml; Inter +
  Fluent ttf and locale json in the private dir; `searchHit` present; 37 rings.
  On-device (V2 harness, APK installed via `install -r`): **clean pt-BR on hardware**
  (`PREFERÊNCIAS`, `Reprodução`, `Aparência`, `Português`, `posição`, `©`, `Biblioteca
  vazia —` em-dash); W-FIX-4b design renders (7 pills, cards, swatches, toggles,
  disabled-row helper); **focus edges verified** — UP from a pill hands focus to the
  top bar (accent ring on the last tab), second UP no-ops there, RIGHT lands on the
  lupa (accent ring); lupa opens the search overlay (field accent ring + IME). Open
  device gap: with the soft keyboard open, typing a no-match term does not show the
  frame-23 empty state on hardware (offscreen smoke with the same empty data passes;
  no QML errors in logcat) — device/IME-specific, tracked as the next debug target.
  The p4a BACK toast is still English on device (the pt-BR patch does not propagate —
  deferred packaging slice). Final APK (98,394,971 bytes) copied to
  `<projects-root>\Refrata4TV-0.1-armeabi-v7a-clean.apk`.
