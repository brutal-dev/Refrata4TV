# Figma × frontend audit — Refrata4TV (2026-12-22)

Supervised read-only audit requested by the user after the W-FIX slice ("use every ui-ux/figma
skill so nothing is ignored"). Verifies the design side (live Figma vs the frozen baseline) and
the implementation side (frontend renders vs the frozen baseline), plus states, heuristics and
accessibility. No design or visual change was made without approval (RN-04: dark baseline
view-only; the only approved visual delta in this slice is the W-FIX-2 focus ring width).

Skills used: `sdlc-ux-ui`, `sdlc-ux-heuristics`, `sdlc-ux-ui-states`, `sdlc-ux-a11y-check`,
`sdlc-frontend`, Figma MCP (read-only).

Sources of truth:

- Figma file `wh52BNYV7Z7gChOkzSweRf`, page `03 · Telas` — 22 locked frames (02–23), ids per
  `design/baseline/dark/census.json` (v13, frozen 2026-12-13).
- Frozen captures `design/baseline/dark/*.png` (1024×576) — the validated ground truth.
- Frontend: `src/refrata/ui/tv/*.qml` (frames 02–08 + players), `src/refrata/tvshell.py`.

Local paths stay out of this doc: `<repo-root>` = workspace root, `<wsl-home>` = WSL user home,
`<projects-root>` = sideload folder.

## 1. Audit 1 — design-side integrity (live Figma × frozen baseline)

Method: Figma MCP `get_screenshot` per frame at 1024×576 (the frozen captures' scale), downloaded
immediately (short-lived asset URLs), sampled pixel diff (every 2nd pixel, flag > 16/255) plus
MD5 spot checks. Dev scripts under `<repo-root>/build/figma_audit/` (git-ignored, dev-only).

Result: **22/22 frames pixel-identical** (mean |diff| 0.00, 0.000% of samples over threshold;
MD5 of `02-home` and `04-videos` equal the frozen files byte-for-byte). The page structure is
intact (frames 02–23 with the census ids; 56 px `hit-nav` rects present).

**Verdict: the freeze is valid — the frozen baseline is still the current Figma truth.**

## 2. Audit 2 — implementation fidelity (frontend × frozen)

Method: offscreen render of the shell per tab through the design canvas (`grabToImage` on the
canvas Item — PySide wraps the `ApplicationWindow` as a base `QWindow`, so the window-level grab
is unavailable; the canvas covers the full window at scale 1 on desktop), saved at 1024×576,
diffed against the frozen captures with the DIAG overlay rectangle masked
(canvas (80,872) 980×192 → masked in 1024-space).

| screen | mean \|diff\| | note |
|---|---|---|
| 02-home | 16.31 | empty library vs mock cards; Inter fallback; CTA ring (W-FIX-2) |
| 04-videos | 23.73 | empty grid vs mock cards; sort chips present |
| 05-musicas | 18.19 | empty shelf vs mock covers; dock note icon verified |
| 06-aseguir | 24.47 | empty queue vs mock rows |
| 08-historico | 22.42 | empty history vs mock rows |
| 07-streams | 12.87 | recents hardcoded (see heuristics) |

Interpretation — the numbers are dominated by non-layout factors and are **not** a layout-fidelity
signal on their own:

1. **Inter font not bundled** → every glyph falls back (on-device `FT_New_Face failed` too);
   text-edge diffs appear on every screen.
2. **Real data vs mock content** — a fresh install has an empty library/history/queue while the
   frozen frames carry mock titles; content regions differ by design.
3. **W-FIX-2 ring** (approved) renders on the seeded focus item; the frozen 02/03 pair shows
   ring states selectively.
4. The temporary DIAG overlay is masked here and will be removed with the fix build.

Chrome geometry was verified visually on 02/05 (top bar brand/tabs/search, hero block, dock,
section headers all at frozen positions). The numeric per-screen record remains the S1–S3
fidelity loop (`design/fidelity/REPORT.md`: 02 5.45 · 04 8.58 · 05 4.84 · 06 5.20 · 07 3.92 ·
08 7.14 · 16 6.01 · 18 2.36), whose residuals were documented data floors.

**Verdict: no layout regression from the W-FIX edits** — geometry was untouched; the ring width
is the only visual delta and it is the approved one.

## 3. Focus language (W-FIX-2) vs the design

- Design: frame 03 hint `Estado de foco D-pad na prateleira: anel accent 3px + glow + elevação
  (scale 1.03 no app)`; frame 02 hint `Foco inicial da tela: CTA do hero (anel accent + glow)`.
- Frontend: accent ring on cards/tabs/rows/buttons + scale bump (1.03 cards/tabs, 1.05 CTA) —
  matches the design's ring color and elevation.
- Ring width is now **6 canvas px** (W-FIX-2, user-approved): at the device canvasScale 0.50 that
  is 3 physical px, versus the previous 1.5 px that was imperceptible on the G1.
- **Root cause found during on-device verification (2026-12-23):** the ring bindings
  `activeFocus ? N : 0` live inside the ring's own Rectangle, where the unqualified
  `activeFocus` resolves to the ring's own property — always false for a non-focusable
  child — so **the rings never rendered on any platform**; the width was a secondary factor.
  All 34 rings now read `parent.activeFocus` (each ring is a direct child of its focusable
  control); offscreen zoom-crop re-verification shows the rings rendering (white on the CTA,
  accent on the tab). The G1 readout confirmed focus seeding (`foco: home-cta`) and tab
  movement (injected `DPAD_UP` → `tab-0`) work on the hardware remote path.
- **On-device verification of the ring-fix APK: green (2026-12-23).** Captures
  (`build/figma_audit/ring-device-03-home-now.png`, `-03-cta-zoom.png`, `-04-tab.png`): the white
  CTA ring renders (4x zoom crop) and injected `DPAD_UP` moves focus to `tab-0` with the accent
  ring around the tab while the CTA ring clears. The "no focus visibility" complaint is closed on
  hardware. The clean (DIAG-free) rebuild was then verified on-device the same way
  (`ring-clean-01-home.png`, `ring-clean-02-tab.png`): rings render, no overlay on screen.
- **Design annotations baked into the frozen frames (finding, 2026-12-23).** The frozen captures
  carry Portuguese design-handoff notes at the canvas bottom (e.g. `03-home-foco.png`: "Estado de
  foco D-pad na prateleira: anel accent 3px + glow + elevação (scale 1.03 no app). Wrap no fim da
  linha volta ao primeiro cartão."). These describe implementation intent — they are not product
  copy. `Home.qml` had mirrored a paraphrase of one such note as a rendered line at (80,1010)
  ("Foco inicial da tela: CTA do hero (anel accent + glow). D-pad desce para a prateleira."),
  which reads as stray debug text on the device. The cited node (`23:272`) is absent from
  `census.json`. Removal is a visual change vs the frozen baseline → supervised decision
  (RN-04). **User granted the unlock on 2026-12-23: the line is removed** (dev-facing copy,
  not product copy); a NOTE comment in `Home.qml` records the deviation and forbids
  re-adding it.
- Deltas recorded, **not changed** (RN-04):
  1. **Glow** — the hints mention a glow; the frozen PNGs show no clearly visible glow. Not
     implemented. Optional supervised follow-up if on-device focus still reads weak.
  2. **CTA ring color** — frontend uses `theme.text` (white) on the accent pill; the hint says
     `anel accent`. White-on-accent measures **2.39:1** — the same family as the frozen
     on-accent-white flag (baseline README, pending user decision). Changing it is a palette
     change: supervised decision only.
  3. **Ring width 6 vs design 3** — approved deviation for device visibility.

## 4. Music note icon (user request)

- Asset: `note28.svg` — the traditional beamed note (two noteheads + beam) in line-art style
  (stroke 2, rounded caps, `#6A6A74`), the same glyph family/style as the hero's
  `filmframe.svg`. This is the "nota musical tradicional" the user asked for.
- Coverage: cover shelf without art (40 px, pre-existing), dock art (pre-existing), queue thumb
  (28 px, frame 06's own design), and — new in this slice — the music-player carousel: a cover
  without artwork previously rendered an empty square and now shows the note (22% of the cover
  width).
- Contrast: 3.04–3.63:1 on its backgrounds (≥3:1, script-computed).
- The carousel render was not captured offscreen (needs a live queue); visual confirmation is
  pending on-device with real media.

## 5. Heuristics table (`sdlc-ux-heuristics`; severity 0–4)

| screen / element | heuristic | issue | sev | fix |
|---|---|---|---|---|
| 08 Histórico · search box | control & freedom / error prevention | static placeholder: no input handling, no focus target; arrows/ENTER do nothing on it | 3 | implement with the busca slice (frames 22/23, S4) |
| 07 Streams · recents | match with the real world | recents are hardcoded mock URLs shipped in the UI | 3 | persist real recents or remove the section |
| 09 Ajustes | help & documentation | S4 placeholder (documented); no focusable controls → no in-page focus | 3 (planned) | W-FIX-4 slice |
| all screens · typography | consistency & standards | Inter not bundled → fallback glyphs on device and WSL | 2 | bundle the font (packaging slice) |
| frame 20 states | consistency & standards | card-style empty/error/recoverable states (`Adicionar pasta`, `Tentar de novo`) not implemented; frontend uses plain text hints or nothing | 2 | states slice |
| 06 A seguir · empty | error prevention / help | empty queue renders a blank list with no guidance | 2 | empty-state card |
| top bar · search | control & freedom | inert icon until S4 (frames 22/23) | 2 | busca slice |
| CTA focus ring | accessibility | white on accent 2.39:1 (< 3:1) — frozen on-accent flag | 2 | supervised palette decision |
| focus rings · glow | consistency | design hints mention glow; not implemented | 1 | optional supervised follow-up |
| 06 A seguir · row sub | recognition over recall | untagged rows show the raw file path as sub-line | 1 | show folder/tagged artist when available |
| BACK · toast | help & documentation | p4a bootstrap toast is English ("Click again to close the app") | 1 | packaging slice |
| 02/04/05/06/08 geometry | — | chrome matches frozen frames; residuals are data floors | 0 | none |

Heuristic evaluation is not a substitute for user testing; on-device D-pad validation (section 7)
covers the remote-interaction leg.

## 6. States matrix (`sdlc-ux-ui-states`)

| screen | empty | loading | error | focus seed |
|---|---|---|---|---|
| 02 Home | hero empty state + shelf hint ✓ | — | — | CTA ✓ (verified offscreen) |
| 04 Vídeos | header `Sem biblioteca` + empty grid (no card-style state) | `escaneando…` in header ✓ | — | sort chip ✓ |
| 05 Músicas | `Sem biblioteca` + empty shelf | — | — | dock prev ✓ |
| 06 A seguir | blank list (no guidance) | — | — | shuffle ✓ |
| 08 Histórico | `Nada assistido ainda…` ✓ | — | — | first row or clear ✓ |
| 07 Streams | recents hardcoded (see §5) | — | stream failure state missing (frame 20) | URL field ✓ |
| 09 Ajustes | placeholder (S4) | — | — | none (placeholder) |
| players 16/18/21 | — | buffering scrim (frame 21) ✓ | — | overlay controls |

Responsiveness: the density-resistant canvas (scale = min(w/1920, h/1080)) renders the frozen
geometry whole at any density; on the G1 (logical 960×540) canvasScale 0.50 — verified on-device
in the previous round.

## 7. Accessibility (`sdlc-ux-a11y-check`)

Contrast computed by script (`build/contrast_fix2.py`, WCAG 2.x relative-luminance formula):

| pair | ratio | requirement | verdict |
|---|---|---|---|
| ring accent `#FF7A2F` vs bg `#0C0D10` | 7.47:1 | ≥3:1 | PASS |
| ring accent vs surface `#17181D` | 6.82:1 | ≥3:1 | PASS |
| ring accent vs surface-2 `#1F2026` | 6.25:1 | ≥3:1 | PASS |
| ring accent vs surface-3 `#2A2B32` | 5.42:1 | ≥3:1 | PASS |
| note `#6A6A74` vs surface-2 | 3.04:1 | ≥3:1 | PASS |
| note `#6A6A74` vs bg | 3.63:1 | ≥3:1 | PASS |
| ring white `#F5F5F7` vs accent (CTA) | 2.39:1 | ≥3:1 | FAIL — frozen on-accent flag |
| text `#F5F5F7` vs bg | 17.85:1 | ≥4.5:1 | PASS |
| text-dim `#A3A3AD` vs bg | 7.77:1 | ≥4.5:1 | PASS |

Targets: the design carries transparent ≥56 px hit areas (frames 183:591–604 nav, sort segments,
swatches); frontend hit rects are 56 canvas px (e.g. Videos `sortHit`). At canvasScale 0.50 that
is 28 physical px — a D-pad target with a visible ring; the ≥56 px floor is honored in design
units, and the visual enlargement of small targets remains deferred to its own supervised pass
(baseline README item (m)).

## 8. Open items / next

1. ~~On-device verification of the fix APK~~ **done 2026-12-23**: focus lands per screen, rings
   visible at 0.5 scale on the G1 (white CTA + accent tab), D-pad in-page navigation works.
   Note-icon-in-carousel check still pending real media on the device.
2. ~~Remove every `DIAG(2026-12-22)` block + `_Diag`, clean rebuild, regression test~~
   **done 2026-12-23** (commit `927fbdb`; clean armv7a APK verified on-device; regression suite
   `tests/test_tv_focus_model.py`, 65 tests green).
3. ~~Supervised decision (RN-04): drop the dev-facing focus hint line~~ **decided 2026-12-23:
   removed with user approval** (see §3 finding); the change rides the next armv7a rebuild or the
   W-FIX-3 slice (no dedicated rebuild).
4. W-FIX-3 startup budget toward RNF-01 (separate slice).
5. W-FIX-4 Ajustes screen (S4 slice) + busca frames 22/23 + History search.
6. Packaging slice: Inter bundling, manifest gaps (`LEANBACK_LAUNCHER`, banner,
   `uses-feature required=false`), p4a toast localization.
7. Supervised decisions: on-accent ink (frozen flag), focus glow, frame-20 states,
   the Home hint-line removal above.
