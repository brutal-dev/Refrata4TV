# Refrata4TV — "fork project": screen analysis and Android TV adaptation spec

> **Mandatory QA:** verification gates (node-by-node WCAG contrast, geometric sanity, visual scale)
> live in `ui-ux-agent-spec.md` (same directory as the working draft). No delivery is declared
> verified without passing them.

> **Status (2026-12-14):** dark prototype complete with **22 frames (02–23)** + `01 · Tokens`,
> locked (view-only); baseline frozen in `design/baseline/dark/` (captures + palette census
> **v9**); the light theme was removed on 2026-12-14 (dark is the single theme); fork icon
> replicated in all top bars with a vector master in
> `src/refrata/resources/brand/refrata4tv-symbol.svg`; TV features already designed: network
> buffering (frame 21), subtitle background box (color/size) and library search (frames 22–23);
> port on branch `main` (TV-only since the 2026-12-15 reorg),
> phase 0.1 (Qt for Android/p4a toolchain) pending. This document is the canonical proposal inside
> the repo; the external working draft remains in `refrata-tv-fork-draft-spec.md` outside the
> repository.

> **Language:** documentation prose is English. The prototype UI is localized in Portuguese
> (pt-BR): screenshots, Figma node names and UI literals quoted in code spans keep the pt-BR forms.

**Base:** Refrata v2.2.1 (installed build + upstream repository, GPL-3.0, © LucsLabs Studios)
**Analysis sources:** `theme.py`, `settings.py`, `docs/brand.md`, 44 QML + 7 shaders (read on the
installed build and checked against the repo).

---

## 1. Extracted design system (the project's real tokens)

### 1.1 Semantic colors — dark theme (the app default)

| Semantic token | Value | Role |
|---|---|---|
| `bg` | `#0C0D10` | overall background (Graphite) |
| `bg-alt` | `#111216` | alternate background |
| `surface` | `#17181D` | cards, panels, sidebar |
| `surface-2` | `#1F2026` | card hover, fields, chips |
| `surface-3` | `#2A2B32` | slider tracks, internal elements |
| `text-primary` | `#F5F5F7` | titles and main text |
| `text-secondary` | `#A3A3AD` | captions, subtitles |
| `text-faint` | `#6A6A74` | metadata, placeholders, disabled |
| `border-subtle` | `#14FFFFFF` (white 8%) | card borders |
| `border-strong` | `#26FFFFFF` (white 15%) | control/button outline borders |
| `glass` | `#B3181A20` (70%) | glass panels over video |
| `glass-strong` | `#E61A1B21` (90%) | intense glass |
| `scrim` | `#CC0C0D10` (80%) | exit/modal overlays |
| `shadow` | `#99000000` (60%) | shadows |
| `inverse` / `inverse-text` | `#F5F5F7` / `#111214` | selected navigation item |

### 1.2 Accent and state

| Token | Value | App rule |
|---|---|---|
| `accent` (Brasa, default) | `#FF7A2F` | primary buttons, progress, eyebrow, highlight word |
| `accent-soft` | accent @ 16% | icon backgrounds, "in progress" row of the queue |
| `on-accent` | `#141414` or `#FFFFFF` | computed by luminance (>0.72 → dark) |
| `status-success` | `#3ECF7A` | green dot (active) |
| `status-warning` | `#F0B43C` | amber dot (paused/partial) |
| `status-idle` | `text-faint` | gray dot |

**Other available accents** (configurable): Coral `#FF5A5F`, Blue `#3E91FF`, Indigo `#6C63FF`,
Mint `#22C3A6`, Amber `#E8A33D`, Pink `#F25C9A`, Graphite `#8E8E93`.

**Light theme:** removed on 2026-12-14 by user decision — the app is designed dark-first and the TV
prototype is **dark-only** (dark-room suitability); the warm light palettes and rebuilds are
discarded. See the decisions-log entry *Light theme removed (2026-12-14)*.

### 1.3 Typography

- **Display:** Segoe UI Variable Display (fallback Inter); large titles in *Light* weight with
  negative tracking (`-1.6` to `-2`); hero 48–76px; page title 68px DemiBold.
- **Body:** Segoe UI Variable Text (fallback Inter); 13–16px.
- **Eyebrow:** 12px Bold, UPPERCASE, tracking `+2.2`, color `accent` (e.g. "CONTINUE ASSISTINDO",
  "OUVINDO AGORA").
- **Numbers:** `tnum` (tabular) in durations, counters and clocks.
- **Icons:** Fluent System Icons (embedded subset, MIT) / Segoe Fluent Icons.

### 1.4 Brand (brand.md rules)

- Symbol: **glass prism in the shape of a play** (white light enters left, leaves as a warm
  spectrum). Always points right; never recolor; "LucsLabs Studios" always beside it.
- Brasa `#FF7A2F` is the brand color; Amber `#FFB36B` and Magenta `#E0398C` punctual in the
  spectrum.
- Assets: `resources/brand/icon-256.png`, `symbol.png`, `splash.png`; key visual
  `docs/images/hero.jpg`.
- Fork: own icon `refrata4tv-symbol.svg` (TV + prism + refraction), see §7.

### 1.5 Components and geometry

| Component | Geometry | States |
|---|---|---|
| Media card (16:9) | radius 18 (large: 28); surface2→surface gradient; bottom scrim; duration badge (black 55%); progress bar (accent) | hover: scale 1.025 + circular white play button |
| PillButton | full pill; h 38–60; variants `accent` / `filled` (inverse) / `outline` (border-strong) / `glass` / `ghost` (surface2) | hover: lighter 1.08; press: scale 0.96 |
| GlassPanel | radius = min(w,h)/2; blur 48 + saturation 0.25; tint rgba(7%,7%,9%,42%); white 12% border | live glass over video |
| Settings card | radius 32; SettingRow with Toggle/Segmented; 8px status dot | — |
| Sidebar (floating rail) | 64px pill; selected item = `inverse` circle with `inverse-text` icon | hover: white 6% |
| Queue | 72px row radius 20; current = `accent-soft` background + `accent` title + EqualizerBars | hover reveals actions |
| SeekBar | surface-3 track, accent fill | — |
| Segmented (options) | container `surface-2` r20 h40; segment text 16 Inter/Medium gap 20 padding 16; active = `surface-3` rect r16 behind + white label; unavailable = `text-faint` | reference: `09 · Ajustes` |

---

## 2. Screen inventory (desktop) and adaptation decision

| # | Desktop screen (QML) | Current content | Android TV decision |
|---|---|---|---|
| 0 | **HomePage** | big greeting, search, "Continue watching" hero with progress, 4 stat cards, 3 shelves (Recently played / Recently added / To listen) | **TV Home**: hero becomes a highlight banner; shelves become focusable horizontal rows; stats become a discreet band or drop out (progressive disclosure) |
| 1 | **VideosPage** | 68px header + search + "Play all" + Segmented (sorting) + card grid | **Videos**: grid kept, with visible D-pad focus; sorting in a dropdown (Menu key / long-press OK) |
| 2 | **MusicPage/MusicStage** | square cover grid; player mode = cover carousel + glass dock | **Music**: cover rows + "Now listening" band with glass dock over a blurred background |
| 3 | **QueuePage** | 72px list, current highlighted, shuffle/repeat/clear | **Up next**: vertical list with focus; per-row actions in the context menu (long OK / Menu) |
| 4 | **NetworkPage** | big URL field + Paste + Play; recent streams | **Streams**: entry via on-screen keyboard (D-pad); URL history as a row |
| 5 | **HistoryPage** | grouped by day (Today/Yesterday/date), search, clear with double confirmation | **History**: per-day list kept; destructive confirmation becomes a focused dialog |
| 6 | **SettingsPage** | 8 pill tabs + SettingRow cards (8 themes) | **Settings**: tabs on top (focusable); cards simplified to what exists on TV (theme, language, playback, sound, subtitles, library, about) |
| 7 | **PlayerView** | full-screen video + glass controls + panels (tracks/speed/EQ/picture/sleep/chapters/info) + picture presets | **TV player**: glass overlay with D-pad controls; panels become focusable pages; picture presets limited to what the SoC supports |
| 8 | **Sidebar** | floating vertical rail (6 items + open + settings) | **Replaced by top bar** (Android TV/Google TV standard) |
| 9 | **QuickPlayer/PiP** | Space preview in Explorer / Windows PiP | **Out of TV scope** (no Explorer; TV PiP is system-level) |

### Patterns that change from desktop to TV

1. **Hover → focus.** Every state that today depends on `containsMouse` becomes a focus state
   (accent ring, scale 1.03, elevation). No action available only on hover.
2. **Mouse/keyboard → D-pad.** ~40 keyboard shortcuts collapse into: arrows (navigate), OK
   (open/play), Back (go back / leave player), Menu (context), remote media keys (play/pause,
   forward/backward).
3. **10-foot UI.** Minimum type ~24px equivalent (today 12–13px); overscan-safe margins (~5% of the
   edge); targets ≥ 56px.
4. **Window → full screen.** No floating sidebar; navigation by top bar with active-tab indicator
   (`accent` or `inverse` like the rail).
5. **Drag and drop → intents.** "Drop files here" becomes "Open file" with a system picker (intent
   `ACTION_VIEW`/`OPEN_DOCUMENT`).

---

## 3. Navigation guide for the prototype (Android TV)

### 3.1 Top bar (replaces the Sidebar)

- Position: top, ~56px of content + safe margin; `bg` background with fade over content (like Google
  TV).
- Tabs: **Home · Videos · Music · Up next · History · Streams · Settings** (+ Search on the right,
  with icon).
- Active tab: `text-primary` text + `accent` indicator/underline; inactive: `text-dim`.
- LucsLabs logo (prism) on the left, clickable → "About" (LucsLabs Studios credits + VideoLAN
  independence).
- Navigation: D-pad left/right moves between tabs and descends into content; Back on the first tab =
  leave the app.

### 3.2 Focus model

- **Focus ring:** 3px `accent` outline + subtle halo (`shadow`), scale 1.03 on the focused card
  (mirrors the current hover).
- **Order:** top bar → first focusable row → rows top to bottom → within a row, left→right with
  "wrap" at the end (returns to the first).
- **Initial focus:** always a visible target on screen entry (dead remote = dead app).
- **Button states (PillButton TV):** rest / focused (lighter 1.08 + ring) / pressed (scale 0.96) /
  disabled (opacity 0.4 — already the app rule).

### 3.3 Player

- Controls appear with any D-pad key and hide after ~4s without interaction (the app already does
  `idleHide`; keep).
- Map: OK play/pause · left/right arrow seek ±10s (with time overlay) · up/down arrow volume · Back
  closes controls / exits · Menu opens panels (tracks, subtitles, speed, audio, EQ).
- Seek bar: focusable, OK opens the "scrubber" with frame preview (desktop already has a hover
  storyboard).
- Subtitles: OpenSubtitles search kept; AI subtitles (Whisper) **out of the TV MVP** (a TV SoC does
  not run it).

### 3.4 Main flows (navigation stories)

1. **Turn on TV → Home** → "Continue watching" hero focused by default → OK resumes from the saved
   point (history already stores `pos`).
2. **Find a file:** Home → Videos tab → grid → OK plays (opens full-screen player).
3. **Music:** Music → cover → OK plays → "Now listening" with glass dock; Back returns to the list
   with the music playing (background via MediaSession).
4. **Stream:** Streams → keyboard → paste/type URL → Play.
5. **Resume:** History → day entry → "Stopped at 4:10" → OK resumes.

---

## 4. "Fork project" prototype frames

Canvas: **1920×1080** (Full HD TV), with a safe-area guide (margin 5% ≈ 96px horizontal / 54px
vertical).

| Frame | Content |
|---|---|
| 00 · Cobertura | fork project cover: Refrata4TV brand mark + "FORK PROJECT · ANDROID TV" + LucsLabs Studios base |
| 01 · Tokens | variable collection (semantic dark colors, accents, status, type scale, radii) |
| 02 · Home | top bar + hero banner "Continue watching" (accent progress) + rows: Recently played, Recently added, To listen; discreet stat card |
| 03 · Home · foco | same frame with a focused card (accent ring + scale) to document the focus state |
| 04 · Vídeos | 16:9 grid with focus on one card + sorting menu |
| 05 · Músicas | square cover rows + "Now listening" band |
| 06 · A seguir | queue list with current item highlighted (accent-soft + equalizer) |
| 07 · Streams | URL field + TV keyboard + recent streams |
| 08 · Histórico | list grouped by day with stop position |
| 09 · Ajustes | tabs + cards (General, Playback, Sound, Subtitles, Library, System, About) |
| 10 · Ajustes · Reprodução | "Playback" card (resume, hw decode, skip intro) + "Player controls" (seek ±, thumbnail progress, overlay timeout) + "Network streaming" row |
| 11 · Ajustes · Som | "Audio output" card (device, normalization, downmix) + "Equalizer" (preset, gain, dialogue boost) |
| 12 · Ajustes · Legendas | "Subtitle appearance" card (size, color via swatches, background box, box color, box size) + "Font & search" (font, auto search, language) |
| 13 · Ajustes · Biblioteca | "Monitored folders" card (movies, series, scan) + "Metadata & cache" (language, online covers, clear cache) |
| 14 · Ajustes · Sistema | "System" card (channel, logs, telemetry) + "Storage" (cache, free space, backup) |
| 15 · Ajustes · Sobre | fork identity (icon 96 + name + license/source/credits rows) + "Updates" card (channel, check, changelog) |
| 16 · Player · vídeo | glass overlay: seek + D-pad buttons + HDR badge + title |
| 17 · Player · painéis | tracks/subtitles panel and speed panel (focus) |
| 18 · Player · música | cover carousel + glass dock over blurred background |
| 19 · Diálogos | confirm "Clear history" (double confirmation) + card context menu |
| 20 · Vazio/erro | empty library, missing file, failed stream |
| 21 · Player · buffering | loading state over video: glass scrim 0.70, controls hidden, accent spinner + "Loading…" |
| 22 · Busca | search over the local library: field + grouped results (Videos/Music/History), first row focused |
| 23 · Busca · sem resultados | no-results state: field focused (accent border + caret), large magnifier, recovery hint |

**Canvas/layers order (decided 2026-12-12):** numbering follows canvas order — `09 · Ajustes` →
tabs `10–15` (Playback…About) → `16–20` (players, dialogs, empty). The Settings family is contiguous
(09 + 10–15) in the left→right column of page 03. `21 · Player · buffering` was added on 2026-12-13
after frame 16. `22 · Busca` and `23 · Busca · sem resultados` were added on 2026-12-14 after 21.

### Figma variables to create (1:1 token mapping)

- Collection `Refrata TV`: mode **Dark** (single mode; Light removed 2026-12-14)
  - `surface/bg`, `surface/bg-alt`, `surface/1`, `surface/2`, `surface/3`
  - `text/primary`, `text/secondary`, `text/faint`, `text/inverse`
  - `border/subtle`, `border/strong`
  - `glass/soft`, `glass/strong`, `overlay/scrim`
  - `accent/primary` (#FF7A2F), `accent/soft`, `accent/on`
  - `status/success` (#3ECF7A), `status/warning` (#F0B43C), `status/idle`
- Text styles: `display/hero` (Light, tracking −1.6), `display/page` (68 DemiBold −2),
  `title/card` (15 DemiBold), `body` (13–16), `eyebrow` (12 Bold uppercase +2.2), `meta`
  (11–12 uppercase +1.6–2.4)
- Radii: `card/16:9` 18, `card/large` 28, `panel` 32, `hero` 36, `pill` 999

---

## 5. Compliance notes

- **GPL-3.0:** the fork must keep the license and mark changes; the prototype derives from Refrata's
  design (© LucsLabs Studios) — attribution mandatory in public materials.
- **Brand:** never recolor the prism; always "LucsLabs Studios" beside it; make clear the project is
  independent from VideoLAN ("VLC" is their trademark).
- **Fork name (decided): "Refrata4TV"** — applied in the prototype (About card, cover, tokens). GPL
  does not protect trademarks; check registration before public distribution.
- **Repository (decided 2026-12-12):** fork created via `gh` at **`brutal-dev/Refrata4TV`**
  (public), full push of upstream `LucsLabsStudios/refrata` `main` (history preserved). Remotes:
  `origin` → fork, `upstream` → LucsLabs. Working clone:
  `<repo-root>` (session moved there; placeholder — local paths stay out of the repo). The Ed25519
  updater requires the fork's own key before any release.
- **Light theme — removed (2026-12-14, user decision):** a warm light palette was derived, audited
  (2026-12-12) and rebuilt as 22 clones on page `04 · Claro` (2026-12-14), and finally **removed from
  the project**: the Figma page was deleted, `design/baseline/claro/` was deleted and the docs went
  dark-only. The product ships dark-first; no light mode is planned. (The 2026-12-12 dark-audit flags
  on-accent white 2.60:1 and text-faint 3.31:1 remain pending-approval notes on the frozen dark
  baseline.)
- **Programmatic audit (2026-12-12, final round):** node-by-node WCAG contrast (effective background
  per solid ancestor) + geometry (overflow/overlap/zero) on the 38 frames. Fixes: `text-faint` dark
  `#82828C`→`#8A8A94` (4.79:1 on surface-2) and light `#6E6F78`→`#66676F` (5.02:1 on surface-2);
  `status-error` dark text `#E5484D`→`#F2555A` (4.85:1 on surface-2; fill keeps `#E5484D` with dark
  ink 4.98:1); Light time badges → white text over black@55 chip; HDR10+ (16 dark) text
  `#08150d`→`#F5F5F7` over `#1F2026` chip; 08 badges realigned to rail 70 (+6px overflow). Known
  auditor false positives: player overlay texts (baked siblings of `video-area`, the per-ancestor
  `effBg` does not see the real background — correct render over dark video). Geometry: OK on the 38
  frames (zero-dim vectors with stroke = legitimate glyph traces).
- **Color semantics & thumbnails (decided 2026-12-12, post-user-audit):** new `status-error` role
  (dark `#E5484D` text 4.98:1 / fill with dark text 4.98:1; light `#B42318` 6.57:1) applied to
  destructive actions (Clear all, Remove from history) in both modes. Dark legibility flags fixed:
  `on-accent` becomes dark text `#0C0D10` over Brasa (7.49:1) and dark `text-faint` rises to
  `#82828C` (4.66:1). HDR10+ badge becomes a neutral feature chip (`surface-2` + `text-primary`),
  coherent with "AV1 · Opus". Subtitle swatches = palette derived from tokens (no status colors; raw
  hex documented as user palette). Thumbnail format per media type: video **16:9** (hero poster fixed
  from 1.90:1 → 711×400; 16:9 thumbs added in History 06→08), music **square** (covers 05 and queue
  06 — 56×56 correct). **Brand persistence:** the fork icon has no light version — icon
  beams/stops/base keep dark values in all Light frames.
- **Port (decided 2026-12-12): option A — PySide6-android.** Keeps the existing stack (PySide6 6.8.1
  + QML in `src/refrata/ui/`, VLC engine in `src/refrata/engine.py`, theme in `theme.py`); least
  rewrite, reuses the design system mapped in the prototype. Known risks: less mature Android
  packaging for PySide6 than desktop (unofficial Android wheels — path via own build/p4a or Qt
  Activity shell), libVLC Android as media backend, and D-pad/10-foot parity to build on the current
  QML. Working branch: `tv-android`.

---

## 7. Fork identity — name and icon (decided 2026-12-12)

### 7.1 Name
- **Refrata4TV** — public name of the fork. Sublines "Android TV adaptation" on the About card.

### 7.2 Icon (frame "Logo · Refrata4TV", page 02 · Componentes — variants 256 / 96 / 48)
Vector SVG composition (layers, back to front):
1. **Minimal LED TV:** rounded body (rx 18) with thin `surface-3` bezel (#2A2B32, stroke 6), `bg`
   (#0C0D10) screen, central foot + rounded base `surface-3`.
2. **Refrata prism (v2 — player shape):** rounded triangle **pointing right** (play-prism,
   stroke-linejoin round, stroke 10 + fill) in `accent` Brasa (#FF7A2F) — follows the original
   symbol shape (play), not a pyramid.
3. **Refracted light (follows the main symbol):** white incident beam (#F5F5F7, transparent→85%
   gradient) entering the prism from the left + refracted exit beam with Brasa → amber gradient
   (#FF7A2F 95% → #F0B43C 70% → transparent), like the original icon's refraction.
4. **Effect:** Brasa glow (drop-shadow 0/0, radius 28/10/6 per variant, accent @50-55%) behind the
   prism — echoes the main app's halo.

### 7.3 Application in the prototype
- **Top bars:** brand tile with the fork icon 48×48 (glow radius 6). Since 2026-12-13 the mark is
  replicated in **all 19 screens** (clone of the 6 vectors of `02 · Home` into the 18 that lacked
  it).
- **Screen headers:** the fork icon lives **only in top bars** (and in identity slots like the About
  card). Page headers (eyebrow + title + sub) stay clean — no icon next to the title — keeping
  consistency with the other screens (decision 2026-12-12).
- **About card:** the main symbol slot (96×96) shows the fork icon; attribution stays in the text
  rows ("Based on Refrata v2.2.1", "GPL-3.0 · © LucsLabs Studios", ""VLC" is a VideoLAN trademark").
- **Runtime note (Figma MCP):** `createNodeFromSvg` sizes the wrapper frame non-deterministically;
  the canonical icon build uses SVG with natural 256 coordinates + `viewBox="0 0 256 256"` + target
  `width/height`, reparenting the 5 vectors to the destination (verified pattern: frame and children
  at the correct scale).
- **About card:** keeps the main symbol (attribution © LucsLabs Studios) above the "Refrata4TV"
  title.
- **Repo master (2026-12-14):** `src/refrata/resources/brand/refrata4tv-symbol.svg` — exact vector
  export of the mark (6 paths + glow filter + 2 linear gradients). The Figma icon frame left the
  canvas in the restore; the repo master is the canonical source until the frame is rebuilt.

### 7.4 Icon asset gaps that affect the app (tracked 2026-12-15, user report)
The cover (`00 · Cobertura`) is a prototype identity sheet and feeds nothing in the app; the icon
gaps that **do** reach the product are tracked here (fix = S1/S4 + packaging, not the cover):
- **About card (Sobre):** `src/refrata/ui/SettingsPage.qml` still loads the pre-fork
  `brand/icon-96.png` in the 96×96 slot; §7.3 requires the fork mark there. Export a 96×96 (and
  256/1024) PNG from the repo master or bind the SVG — S1/S4.
- **Rail / OS association:** `Sidebar.qml` (`icon-256.png`) and `assoc.py` are desktop-only and leave
  with the cleanup slice (`docs/04-backend.md` §5.4); the TV build does not consume them.
- **Packaging:** `tv_banner` / `ic_launcher` are still placeholders (manifest "TV banner pending") —
  export the fork mark at the required sizes in the packaging slice (S4).
- **Cover (this page):** fixed per user option C (2026-12-15) — see the changelog below. Outside the
  frozen baseline set (02–23 + `01 · Tokens`), so no baseline capture changes.

### 7.5 Developer credit (@brutal-dev) — decided 2026-12-15
The Android TV fork is developed by **@brutal-dev** (https://github.com/brutal-dev). The user asked
to be credited alongside the upstream attribution. Credit appears in: the cover attribution line
(`00 · Cobertura`, text `7:9`), both READMEs ("Attribution and license"), this section, and the
About card footer (`SettingsPage.qml`). Upstream credit (© LucsLabs Studios, GPL-3.0, VideoLAN
trademark notice) is never removed — the fork credit is additive.

---

## 6. Fork priorities — AV1 & Chromecast (decided 2026-12-12)

The fork focuses on **AV1 decoding** and **Chromecast**; these priorities are first-class in the
product and the prototype:

### 6.1 AV1 decoding
- **Default codec = AV1** in the new Settings control (card "Decodificação & Chromecast", screen 09):
  segmented `Auto | AV1 | HEVC | H.264` with AV1 selected by default; HEVC/H.264 as fallback options.
- **Video player (screen 16):** in-use codec chip on the meta line — `[chip icon] AV1 · Opus`
  (surface-2, r18, icon `text-secondary`, label `text-primary`), next to the HDR10+ tag
  (`status-success`). The chip reports the active video+audio codec, not the container codec.
- Backend (when ported): AV1 hwdecode via `avcodec-hw any` with explicit `av1` preference in the
  priority selector; status "ativo — avcodec-hw any" already documented on screen 09.
- Codec segmented (card "Decodificação & Chromecast"): full Android TV platform set —
  `Auto | AV1 | VP9 | HEVC | H.264 | MPEG-2 | VC-1` — with three states: selected (`surface-3` chip +
  white label), available (`text-primary`) and **unavailable (`text-faint`)** per the device's
  `MediaCodec`. Prototype reference: Google TV 2023+ (hw AV1) → MPEG-2/VC-1 without a decoder on the
  device. fs16 `text-secondary` caption: "Cinza = indisponível neste dispositivo." At runtime, the
  list is populated via `MediaCodecList` (video decoders) with a disabled style for missing codecs.

### 6.2 Chromecast
- **Video player:** dedicated Chromecast button on the action row (glass-strong circle 56, cast icon
  24 `text-primary`), left of the utility icons; queue stays secondary.
- **Settings:** device select "Living Room ▾" on the "Decodificação & Chromecast" card (surface-2
  pill h40 r20, centered label+chevron group), discovery via DIAL/Cast.
- Technical roadmap: Cast sender support (DIAL + receiver app) and direct-stream fallback when no
  device is around.

### 6.3 Video player transport (10-foot ergonomics)
- Central cluster `[−10s 72 | play 96 | +10s 72]`, gap 32, full radius (r36/r48) — play:sides
  hierarchy ≈ 1.33 (same language as the music player's `MusicStage`, at stage scale).
- Action-row buttons: `[icon 24 + 8 + label]` groups centered on the frame; targets ≥ 56px.

## Dark theme frozen baseline (2026-12-12)

The dark theme becomes **view-only**: the 19 screens (02–20) and the `01 · Tokens` frame are locked
in Figma and captured in `design/baseline/dark/` in the repo (PNGs + census.json with
hex@opacity per screen). Design changes require a supervised unlock and a record in the baseline
README; the light theme, the previous outlet for changes, was removed on 2026-12-14 (dark-only).

Pre-freeze revert (undue light inheritance in dark):
1. 12 · Legendas (dark): `Cor do texto` row = [F5F5F7, FF7A2F, A3A3AD, 8A8A94, 0C0D10] (removed
   inherited #C2410C; ink = 0C0D10 by user decision).
2. 12 · Legendas (light): slot 4 #6E6F78 off-token → #66676F.
3. 16/17 Player (light): HDR10+ chip → #16171A; metadata over media stays #A3A3AD.
4. 01 · Tokens (dark): on-accent #0C0D10 (7.49:1), faint #8A8A94, unified note (removed #82828C).

## User restore to the pre-fixes state (2026-12-13)

The user restored the Figma file (client-side) to version `2432184978923915303`. Resulting state:
19 dark + 19 light screens present, canvas in the old arrangement, no locks. Policy reaffirmed:
**dark theme = view-only** until explicit approval of a specific change; locks re-applied (19 screens
+ `01 · Tokens`). Baseline re-captured (PNGs + census v3 in `design/baseline/dark/`). Pre-audit
values stay frozen as-found (on-accent white 2.60:1, faint `#6A6A74`, Subtitles row with status
colors, HDR green `#3ECF7A` + text `#08150D` on 16, scrims 760 on hero 02/03) — flags recorded as
pending approval, not fixed. The light frames and the icon frame left the canvas in this restore;
the light rebuild starts from the policy captures in `design/baseline/claro/` and the icon master
lives in the repo.

## Baseline v4–v9 and fixes (2026-12-13/14)

- **(c)** Brand icon replicated in the 18 dark screens that lacked it (clone of the 6 vectors of
  `02 · Home` at (85,32)–(123,58)); census v4; 4× zoom verified on 04/12/16.
- **(d)** Network buffering feature (see section below): row on 10 + frame `21 · Player · buffering`
  (id 132:198); census v5.
- **(e)** Feature bugfix: mark hidden on 21 (6 vectors `visible=false`; the census counts all nodes,
  the PNG is the ground truth); the 4 collapsed pills on 10 replaced by the 09 segmented pattern
  (container `1f2026` r20 + highlight `2a2b32` + white active label); census v6.
- **(f)** Highlight of the 10 segmented with `cornerRadius=16` (same as 09's highlight; geometry does
  not change the census).
- **(g)** Subtitles feature (see section below); census v7.
- **(h)** Brand mark removed from the 3 player screens (16/17/18): the mark floated over the media,
  violating §7.3 (mark only in top bars and identity slots; players have no top bar). Explicit user
  approval (reported on 16, scope extended to 17/18); 6 vectors deleted per screen; census v8;
  Gate C (4× zoom top-left + full frames) passed on all three.
- **(i)** Search feature (see section below): frames `22 · Busca` and `23 · Busca · sem resultados`;
  census v9.

## Feature: search (2026-12-14)

Explicit user approval over the dark view-only (new frames only). Scope:
1. `22 · Busca` (id 150:198): top bar cloned from 04 with the top-right lupa in the active state
   (outline Brasa 2px, fill none) and a 56×56 hit area (the 32×32 original is below the ≥56px
   floor); search field h64 r32 (`17181d`, border `6a6a74` 2px — `2a2b32` failed Gate A2 at 1.38:1);
   results grouped by type with counts (Vídeos 3 / Músicas 2 / Histórico 1), rows h72 r20, first
   row focused (Brasa ring, `1f2026` fill). Initial focus: first result. Back clears and closes.
2. `23 · Busca · sem resultados` (id 151:212): field focused per the 07 pattern (accent border +
   caret), 64px lupa, "Nenhum resultado" + recovery hint (Ajustes › Biblioteca). Initial focus:
   the field.
3. States matrix (ux-ui-states): field — empty (placeholder) / filled / focused (accent); results —
   list (22) / none (23). Loading is out of scope (local search is instant). No hover dependency.
4. Hygiene note: screens 04/07 carry duplicated mark vectors (12 instead of 6, as-found from the
   (c) replication) — visual no-op, census inflation; left untouched (view-only), flagged for a
   future supervised cleanup. The new frames were deduplicated to 6.

## Feature: network buffering (2026-12-13)

Explicit user approval over the dark view-only. Scope:
1. `10 · Ajustes · Reprodução`: `Streaming de rede` row (card 430→520) with segmented pills
   `Auto` (default, accent + on-accent ink 0C0D10) / `Leve` (300ms) / `Padrão` (1000ms) /
   `Pesado` (3000ms); helper text text-secondary.
2. `21 · Player · buffering` (id 132:198): clone of 16 with the control layer hidden (central
   cluster + sibling plates, bottom pill row, top-right cluster), glass scrim 181A20@0.70, accent
   spinner arc 56×56 + label `Carregando…` text-primary. Back, meta, timeline, badges and mark
   preserved (the mark becomes hidden in this state — see (e)).
3. `16 · Player · vídeo`: reverted to the approved state (playing with controls).
Technical mapping (port): presets → `:network-caching=300|1000|3000` in libVLC media option;
`Auto` = VLC default (omitted); QSettings persistence `streaming/network-caching`; effect on new
media opens. v2: adaptive cache (rise on stall) and stream hint on the Streams screen.

## Feature: subtitles — background box color and size (2026-12-13)

Explicit user approval over the dark view-only. In `12 · Ajustes · Legendas` (card "Aparência da
legenda" 430→610, 5 rows pitch 90px), two new rows after "Caixa de fundo":
1. `Cor da caixa` — 4 swatches ELLIPSE 40×40 (Preto #000000, Branco #FFFFFF, Carbono #17181D,
   Grafite #2A2B32), right-rail 1080. Carbono = card fill; text-faint #6A6A74 2px ring on all
   swatches (color-chip) for legibility.
2. `Tamanho da caixa` — percent slider (track #2A2B32 r3, fill #FF7A2F, knob #FFFFFF 24×24, label
   "100%"), geometry of the text "Tamanho" slider.
Technical (port): color/padding via the subtitle renderer (ASS/SSA or Qt overlay); QSettings
`subtitles/background-color` and `subtitles/background-size`.

## Fork documentation (2026-12-14)

- `README.md` rewritten for the fork: proposal, new icon, everything the project offers (10-foot UI,
  screens 02–23, AV1/Chromecast, buffering, subtitle box, search, themes, updater with own key), prototype
  gallery and phase roadmap. Documentation prose is English; a pt-BR README mirror is kept at the repo
  root by user decision (2026-12-14, linked after Brand in `README.md`). The prototype UI stays
  localized in pt-BR.
- This proposal brought into the repo as `docs/fork-project-spec.md` (canonical source in the
  project; renamed from `fork-draft-spec.md` on 2026-12-15 — user decision).
- `docs/brand.md` gains the Refrata4TV icon section; vector master in
  `src/refrata/resources/brand/refrata4tv-symbol.svg` (exported from the prototype on 2026-12-14).
- `docs/android-tv.md` with encoding fixed and the frame 21 mapping row.
- Prototype state: 22 locked dark frames + `01 · Tokens`; baseline v9; dark-only (light removed
  2026-12-14); phase 0.1 (toolchain) pending on branch `tv-android`.

## Light theme removed (2026-12-14)

User decision: the warm light mode was not liked and was removed from the project. Scope:
1. **Figma:** page `04 · Claro` (the 22 light clones built the same day) deleted; the canvas keeps
   `03 · Telas` (22 locked dark frames, verified intact after the deletion), `01 · Tokens` and
   `02 · Componentes`.
2. **Repo:** `design/baseline/claro/` deleted — the old policy captures (commit 4482a83) and the new
   captures/census, which never reached a commit.
3. **Docs:** README (EN + pt-BR mirror), this spec and `docs/brand.md` rewritten to dark-only.

The light rebuild (warm palette `F4F1EC`/`1B1A18`/`A84A08`, recolor rules, gates A–C) is discarded
and survives only in the session history. The product is dark-first by design (dark-room suitability);
no light mode is planned.

## Target-size correction (2026-12-14)

- §2 "Patterns that change from desktop to TV", item 3: TV targets **≥ 48px → ≥ 56px**. The binding
  rule is ≥56px (`docs/android-tv.md` UI guidelines + requirements); the 48px figure was a draft
  inconsistency. User decision at step-5 closure (2026-12-14); flagged in `docs/STATUS.md` and
  `docs/05-frontend.md` §5/W5.

## Rename to "fork project" + cover icon gap (2026-12-15)

- User decision: the project is no longer called "fork draft" — renamed to **"fork project"**
  everywhere. This file moved `docs/fork-draft-spec.md` → `docs/fork-project-spec.md`; in-repo
  references updated (README EN + pt-BR mirror, `docs/README.md`, `android-tv.md`, `brand.md`,
  `01/03/05/06` docs, ADR-0002, `STATUS.md`). Historical entries above keep the old file name.
  The external working draft (`refrata-tv-fork-draft-spec.md`, outside the repo) keeps its own
  name. Stale fact fixed in the status block: the port lives on `main` (TV-only branch, 2026-12-15
  reorg), not `tv-android`.
- Cover icon gap (user report) — **resolved 2026-12-15:** `00 · Cobertura` (frame `7:2`) had carried
  the pre-fork icons (`logo-lucslabs` 240×240 + `symbol-lucslabs` 120×120) while the 19 screens
  received the fork mark in their top bars on 2026-12-13. User approved the fix (option **C**: fix
  the cover + track the app-side icon gaps → §7.4). Final canvas state: a single **centered fork
  mark** (canonical 6 vectors `186:228..233` over the glow `7:3`) replacing the old two-slot layout;
  eyebrow `7:6` = "FORK PROJECT · ANDROID TV", attribution `7:9` ends "… fork por @brutal-dev"; both
  re-centered on x=960 and verified by screenshot (gate C). The mark was later set to ~256 wide (user decision 2026-12-15, matching the 256 icon master); a
  group-resize attempt produced render artifacts and was replaced by a faithful import of the repo
  SVG master (frame `192:2`), re-verified. The cover is outside the frozen baseline
  set (02–23 + `01 · Tokens`), so no baseline capture changes.
- Developer credit (user decision 2026-12-15): the fork developer tag **@brutal-dev** is credited
  alongside the upstream attribution — cover attribution line, both READMEs, spec §7.5, and the
  About card footer (`SettingsPage.qml`). Additive only; upstream credit untouched.