# Frozen baseline — Dark theme (Refrata4TV)

**Freeze:** 2026-12-12 · **User restore:** 2026-12-13 (Figma version `2432184978923915303`) ·
**Figma file:** `wh52BNYV7Z7gChOkzSweRf` · **Page:** `03 · Telas` (1:28)

## Policy (in force since 2026-12-13)

The dark theme is **view-only** and the **single theme**: the 22 screens (02–23) and the
`01 · Tokens` frame are **locked** in Figma. No change in dark without the user's explicit approval
for a specific item — the light theme, the previous outlet for changes, was removed from the project
on 2026-12-14 (entry (k)). Damage/regression on a dark screen: report and request a supervised unlock.

## Captured state (restored baseline, "as-found")

- `*.png` — 1920×1080 screenshot (render 1024×576) of each dark screen after the restore.
- `census.json` — id, `locked`, root fill and hex@opacity histogram of solid fills/strokes per screen.

The user's restore returned dark to the **pre-audit-fixes** state. Values frozen as they are:

- on-accent: white `#FFFFFF` over Brasa (**2.60:1 — WCAG AA flag pending approval**; audited
  alternative `#0C0D10` = 7.49:1). (n) applied the audited ink on 2026-12-14; **(o) reverted the
  same day by user decision — the validated layout keeps the frozen value.**
- text-faint: `#6A6A74` (pre-audit value; the audited one was `#8A8A94`). (n) rose it to `#8A8A94`;
  **(o) reverted by user decision — the validated layout keeps the frozen value.**
- 12 · Legendas: original "Cor do texto" row with `#3ECF7A` and `#F0B43C` (status colors).
- 16 · Player · vídeo: HDR10+ icon green `#3ECF7A` + off-token HDR text `#08150D` (as-found). (n)
  normalized it to `#0C0D10`; **(o) reverted by user decision.**
- 02/03 · Home: 760px scrims on the hero (residuals of an earlier layout, as-found).

These items are **not bugs to fix now** — they are the baseline chosen by the user and the
validated layout keeps them. (n) tried to fix them on 2026-12-14; **(o) reverted the same day by
user decision** (the palette change was not authorized). Remaining registered items: the 18 glow
exception and the sev-1 hygiene notes from (j)/(m).

## Dark palette (frozen as-found)

bg `#0C0D10` · surface `#17181D` · surface-2 `#1F2026` · surface-3 `#2A2B32` ·
text `#F5F5F7` / `#A3A3AD` / `#6A6A74` · accent `#FF7A2F` · on-accent `#FFFFFF` (flag) ·
status-success `#3ECF7A` · status-warning `#F0B43C` · video-area `#101114` · glass `#181A20`/`#1A1B21` ·
configurable accents `#FF5A5F #3E91FF #6C63FF #22C3A6 #E8A33D #F25C9A #8E8E93`.

Registered exceptions: brand icon (Brasa, persistence across modes); overlays over dark media;
zero-dim glyph traces with stroke.

## Baseline update log

- **2026-12-12** — initial freeze (locks + captures + census v1) after reverting the light inheritance.
- **2026-12-13 (a)** — census v2 + re-capture of 7 screens after the on-accent ink fix (icons/knob in Brasa).
- **2026-12-13 (b)** — client-side restore by the user to `2432184978923915303`; locks re-applied
  (19 screens + `01 · Tokens`); captures + census v3 re-done; view-only policy reaffirmed.
- **Policy captures** — light captures (19 screens + tokens) in `../claro/` (commit 4482a83). The
  light frames **left the canvas** after the restore (page 1:28 has only the 19 dark); the light
  rebuild will come from the spec + policy PNGs, in its own supervised phase.
- **2026-12-13 (c)** — brand icon replicated in the 18 dark screens that lacked it (explicit user
  approval; clone of the 6 vectors of `02 · Home` at (85,32)-(123,58)); captures + census v4 re-done;
  census 19/19 `HAS`. Visual verification 4× zoom on 04/12/16 ok.
- **2026-12-13 (d)** — **network buffering** feature (explicit user approval over view-only):
  "Streaming de rede" row with segmented pills Auto/Leve/Padrão/Pesado on 10 · Reprodução (card
  430→520); new frame **21 · Player · buffering** (id 132:198, clone of 16 with the control layer
  hidden + glass scrim 0.70 + accent spinner arc + "Carregando…"); 16 reverted to the approved state
  (playing). Captures 20 screens + census v5. New UI uses the audited on-accent `#0C0D10` (7.49:1),
  not the frozen white.
- **2026-12-13 (e)** — buffering feature bugfix (reported by the user):
  - **21 · Player · buffering:** the brand mark (6 vectors) was visible through the 0.70 scrim —
    now `visible=false` on the 6 vectors (the loading state does not show the mark). The vectors stay
    in the tree and the census counts them ("counts all nodes" methodology); the PNG is the visual
    ground truth.
  - **10 · Ajustes · Reprodução:** the 4 fixed-width pills collapsed the text on the edges
    (auto-layout reduced 92/84/96/88 → hug 36/36/54/57). Replaced by the **segmented pattern of
    `09 · Ajustes`** (Decodificação & Chromecast): single container `1f2026` r20 h40 + texts
    Inter/Medium 16 (gap 20, padding 16) + active highlight `2a2b32` (surface-3) behind + text
    `ffffff`; inactive `f5f5f7`. Auto active. No new hex; contrasts: ffffff/2a2b32 = 14.1:1,
    f5f5f7/1f2026 = 14.9:1 (AA+).
  - Captures re-done for 10 and 21; census v6 (only 10 changed; 21 same due to the hidden node).
- **2026-12-13 (f)** — refinement of the 10 segmented (reported by the user): the active highlight
  (`segment-highlight`, 57×32 `2a2b32`) had `cornerRadius=0` (square) inside the rounded container.
  Fixed to **`cornerRadius=16`**, same as the reference highlight of `09 · Ajustes` (rect 49×32 r16).
  `cornerRadius` is geometry (not fill) → census hex of 10 unchanged; PNG re-captured.
- **2026-12-13 (g)** — **subtitles** feature (explicit user approval over view-only): on
  `12 · Ajustes · Legendas`, card "Aparência da legenda" 430→610 (5 rows, pitch 90px) with two new
  rows after "Caixa de fundo":
  - **"Cor da caixa"** — 4 swatches `ELLIPSE 40×40` (Preto `#000000`, Branco `#FFFFFF`, Carbono
    `#17181D`, Grafite `#2A2B32`), right-rail 1080. Carbono = card fill → invisible without border;
    applied **ring `text-faint #6A6A74` 2px** on all swatches (standard color-chip) for legibility
    over the card.
  - **"Tamanho da caixa"** — percent slider (track `2a2b32` r3, fill `ff7a2f`, knob `ffffff` 24×24,
    label `100%`), geometry identical to the text "Tamanho" slider.
  - No new token outside `#000000`/`#FFFFFF` (canonical, subtitle rendering colors). Capture 12
    re-done; census v7. Parity in the light rebuild.
- **2026-12-14** — documentation language unified to English (pt-BR mirror removed); this README
  translated. pt-BR UI literals are kept in code spans (Figma node names, row labels) and in the
  screenshots, which show the pt-BR localization.
- **2026-12-14 (b)** — pt-BR README mirror restored by user decision (`README.pt-BR.md`), linked
  after Brand in `README.md`; docs remain English-only.
- **2026-12-14 (h)** — **brand mark removed from the 3 player screens** (bug reported by the user on
  16, scope extended to 17/18 with explicit approval): the mark (6 vectors @ (85,32)–(123,58)
  screen-relative) floated over the media, violating §7.3 (mark only in top bars and identity slots —
  players have no top bar). The 6 vectors were deleted from `16 · Player · vídeo` (13:180),
  `17 · Player · painéis` (13:205) and `18 · Player · música` (13:239). 21 · buffering already had
  the mark hidden (`visible=false`, entry (e)) — left as-is. Gate C on all three: 4× zoom of the
  top-left region clean; full frames intact. Census deltas per screen: `2a2b32` −3, `0c0d10` −1,
  `ff7a2f` −2 (solid paints of the 6 vectors; the 2 gradient vectors contributed only strokes).
  Captures re-done; census v8 = 20 frames.
- **2026-12-14 (i)** — **search feature** (explicit user approval): two new locked frames —
  `22 · Busca` (id 150:198) and `23 · Busca · sem resultados` (id 151:212). Design: clone of the
  04 top bar (nav + mark) with the top-right lupa in the **active** state (outline Brasa, stroke
  2px, fill none) and a **56×56 hit area** (the original 32×32 frame is below the project's ≥56px
  target floor); search field h64 r32 (fill `17181d`, border `6a6a74` 2px = 3.63:1 on bg — the
  `2a2b32` border failed Gate A2 at 1.38:1 and was replaced); 22 shows grouped results
  (Vídeos/Músicas/Histórico, rows h72 r20, first row focused with the Brasa ring); 23 shows the
  no-results state (field focused per the 07 pattern — accent border + caret — plus a 64px lupa
  and a recovery hint). Gates A/A2/B/B2/C passed on both. Note: the pre-existing screens 04/07
  carry **duplicated mark vectors** (12 instead of 6 at identical coords, as-found from the (c)
  replication) — a visual no-op that inflates the census; left untouched (view-only), flagged for
  a future supervised cleanup. Census v9 = 22 frames.
- **2026-12-14 (j)** — **canvas reorganization + full audit of the 22 dark frames** (user request;
  skills ux-heuristics / ux-ui-states / ux-a11y-check + programmatic gates):
  - Canvas: frames re-laid as a 6×4 grid in numeric order 02–23 (pitch 2120×1280, gutter 200).
    Position-only change; per-frame captures remain valid (Gate C not re-run per screen).
  - **Gate A:** pass over the frozen baseline. Registered flags re-confirmed (not new failures):
    on-accent white 2.60:1 on Brasa (all ffffff-on-accent instances); text-faint `6a6a74` below
    4.5:1 at 15–20 px (helpers, license rows, queue indexes, placeholders, 16/21 video-output line
    over `101114`); HDR off-token `08150d` over green (contrast itself passes). Disabled codec chips
    exempt (inactive state). No unfrozen new text-contrast failure.
  - **Gate A2:** pass. Focus/accent strokes 6.25–7.47:1; field borders in 22/23 corrected to
    `6a6a74` (3.63:1) / accent (7.47:1); 12 swatch rings 3.31:1. Icon glyphs verified visually at
    4× zoom (baseline PNG): the automated ancestor-chain analysis is polluted by degenerate
    white-filled wrapper frames in icon slots (fill `ffffff@1`, no visual impact) — hygiene finding,
    severity 1.
  - **Gate B:** pass. Single registered exception: 18 · música glow `ELLIPSE` 1100×1100 @ y −150,
    clipped by the frame (`clipsContent=true`) — blur/glow beyond screen, registered exception class.
  - **Gate B2:** zero text-text intersections >25% across the 22 frames.
  - **Heuristics pendings (severity 1–2, no 3/4):** top-bar nav targets 41 px, segmented controls
    40 px, swatches 40 px, filter bar 52 px (below the ≥56 px floor); 07/08 field borders not
    perceivable in unfocused state (fill-only) with placeholder at 3.2:1; duplicated mark vectors
    (12 instead of 6) in 04/07-class screens; degenerate white wrapper frames in icon slots.
  - **Verdict:** gates closed; no severity 3/4. Claro phase unlocked, pending user confirmation of
    its acceptance criteria.
- **2026-12-14 (k)** — **light mode removed from the project** (user decision: the light mode was
  not liked). The 22 light clones on page `04 · Claro` (built the same day) were deleted from the
  canvas; `design/baseline/claro/` was deleted (the old policy captures of commit 4482a83 and the
  new captures/census, which never reached a commit); README (EN + pt-BR), spec and brand docs
  rewritten to dark-only. The light rebuild (warm palette `F4F1EC`/`1B1A18`/`A84A08`, recolor rules,
  gates A–C) is discarded and survives only in the session history. Dark remains the single frozen,
  view-only theme; page `03 · Telas` verified intact after the deletion (22 frames, 02–23).
- **2026-12-14 (l)** — **theme switcher removed from the Geral tab** (user decision after the light
  mode removal): in `09 · Ajustes` (12:228) the label "Tema", the Escuro/Claro segmented (12:272, with
  its `2a2b32` active highlight and moon/sun icons) and the helper "Escuro é ideal para filmes; claro
  tem tons quentes e suaves." were deleted. Card "Aparência" (12:268) reflowed: Idioma / Cor de
  destaque / swatches moved up 90 px (pitch preserved), height 430→340; the card below (12:290) moved
  y 860→770 (30 px gap preserved). Right column and the Decodificação & Chromecast segmented (the
  spec's segmented reference) untouched. Gates: B/B2 pass (0 fails; no residual "Tema/Claro/Escuro");
  C pass (full frame + 2× zoom of the card). 09 re-captured; census v10 (deltas vs v9: `1f2026` −1,
  `2a2b32` −1, `ffffff@1` −4, `f5f5f7` −2, `a3a3ad` −3).
- **2026-12-14 (m)** — **hygiene + field-accessibility pass** (general user approval after the light
  mode removal — "faça o que for mais recomendado"):
  - **Mark dedup 03–09:** 6 duplicate vectors removed per screen (12→6; visual no-op, 04 confirmed
    identical). The `ffffff@1` icon-slot wrappers from (j) were **not reproduced** by an absolute-bounds
    scan of all 22 frames — left registered as severity 1.
  - **07/08 fields:** border `6a6a74` 2px added to `19:266` ("Buscar no histórico", 08 — the 22/23
    unfocused pattern; 3.63:1 vs bg, ≥3 A2); placeholders `19:221`/`19:267` `6a6a74`→`a3a3ad`
    (text-secondary; 6.5:1 on `1f2026`).
  - **Gates:** A on 07/08 — the 10 remaining flags are the frozen ones (faint 3.63/3.31, on-accent
    2.60); no new failure. B/B2 on 03–09 = 0. C: 07/08 fulls + 2× zoom of the 08 field + 04 no-op.
  - **Deferred to its own supervised pass:** ≥56 px target enlargement (top-bar nav, segmented,
    swatches, filter bar) — it changes the visual rhythm across many screens and deserves its own
    acceptance criteria.
  - 07/08 re-captured; census v11 (03–09 recomputed; 03 corrected to include the as-found hero scrim
    `16171b@1.00:1`, subcounted in v9).
- **2026-12-14 (n)** — **pendings treated with user approval** ("pode mexer nas pendências"):
  - **on-accent:** white→`#0C0D10` over Brasa on every accent-background text/icon (17 nodes; 7.49:1).
  - **text-faint:** `#6A6A74`→`#8A8A94` (157 nodes; 4.79–5.7:1).
  - **HDR:** off-token `#08150D`→`#0C0D10` on the green chip (16/21; 9.7:1, on-token).
  - **targets ≥56px:** transparent hit areas (`000000@0.00`) on nav items (top bar), segmented
    controls / dropdowns / filter pills and 40px swatches; visual rhythm untouched.
  - **Gates:** A — 658 texts, 0 real failures (the HDR10+ pair is the baked-sibling false positive,
    9.7:1 on the green chip). B/B2 — 2-level check: only the registered 18 glow exception. Note: the
    (m) B/B2 claim was vacuous (`absoluteTransform` is unavailable in this runtime); re-verified here
    with relative accumulation. C — 22 fulls re-captured + 2× zooms (04 button/filter, 08 field, 16 chip).
  - 22 captures re-done; census v12.
- **2026-12-14 (o)** — **reversal of the (n) palette by user decision** ("não autorizei isso; o
  layout já tinha sido validado"): on-accent white restored over Brasa, text-faint restored to
  `#6A6A74`, HDR restored to `#08150D` (16/21). The frozen flags (2.60:1 / 3.31–3.63:1 / off-token)
  return to pending status on the validated layout. Kept from (n): the transparent ≥56px hit areas
  (no visual change) and the (m) structural fixes. 22 captures re-done; census v13.
