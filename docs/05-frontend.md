# 05 — Frontend (Refrata4TV)

> **Status:** CLOSED with adjusted scope — **groundwork + handoff** (2026-12-14, user-approved).
> The step's exit criteria (screens per prototype, build passing, performance RNFs measured) **require
> the Qt/Android toolchain** (S0.1) and are **deferred with the verification plan in §7**. Nothing
> below claims a verified UI.
> **Read before:** `docs/01-requisitos.md`, `docs/03-arquitetura.md`, `docs/04-backend.md`,
> `docs/fork-draft-spec.md` (§2–§4), `docs/android-tv.md` (mapping), `design/baseline/dark/` (v13).

## 1. Scope & outcome

The TV UI must be **built against the frozen dark design** (22 frames, 02–23) and **verified by
screenshot** — verification that is impossible in the current environment (no Qt render context, no
Android toolchain, noisy QML lint). The user chose *groundwork + handoff*: this step delivers a
measured audit of the current QML, a per-frame implementation plan concrete enough to execute quickly
once the toolchain exists, and the verification protocol. One small, spec-backed code change was made
and verified to the extent possible here (§3).

## 2. Audit (facts measured in this environment, 2026-12-14)

| Fact | Evidence |
|---|---|
| UI surface | **45 QML files + 14 shaders** in `src/refrata/ui/` |
| TV focus/key infrastructure ≈ zero | Only 2 hits for `FocusScope` / `Keys.on*` / `focus: true`: `Main.qml:83` (`focusSink`), `QuickPlayer.qml:378` |
| Hover-dependent states | **19 files** use `containsMouse`/`hovered`/`hoverEnabled` — counts in §5/W3 |
| `qmllint` (PySide6 venv) | Exists, but on app QML emits ~7.6k lines over `ui/` — almost all *Unqualified access* for Python-injected contexts (`theme`, `player`, `appctl`, `hdrout`) it cannot see. **Not usable as a raw pass/fail signal**; usable as a **baseline diff** (method in §7) |
| Headless Qt | `QtQml` imports and `QGuiApplication` runs offscreen; **rendering** still needs the engine + Python contexts + (for video) libVLC |
| `Main.qml` coupling | Desktop-shaped: `Window` (floating, min 1040×660), HDR scRGB path (`hdroutput`), tray (`--background`), `Sidebar` rail |

## 3. Code change made in this step

- **`2947c04` — remove the theme switcher from `SettingsPage.qml`** (the "Tema" row with Escuro/Claro
  `Segmented`). Rationale: ADR-0002 dark-only; frozen design decision (l) ("Tema switcher removed
  from 09"); step 4 noted the removal as step-5 work. `theme.py` already forces dark since S1a, so the
  control was a no-op.
- **Verification (limitable here):** qmllint baseline diff on `SettingsPage.qml` (line-number-stripped
  multiset): only warnings for the removed lines disappeared, **no new entries**; `pytest` 34 passed;
  no other reference to `themeSeg` in the repo. Visual check deferred (§7).

## 4. Implementation plan — frames 02–23 → QML

Baseline for every row: `design/baseline/dark/<frame>.png` (v13). "States" = the coverage required by
the frontend skill (`ux-ui-states`): loading / empty / error / success / focus / disabled.

| Frame (pt-BR literal) | Target file(s) | TV change (source: spec §2–§4, android-tv.md) | States |
|---|---|---|---|
| 02 · Home | `HomePage.qml`, `Shelf.qml`, **new `TopBar.qml`** | Top bar replaces Sidebar; hero "Continue watching" (accent progress); shelves → focusable horizontal rails; discreet stat band; hero focused on entry | focus, empty (→20) |
| 03 · Home · foco | `MediaCard.qml`, `Shelf.qml`, `PillButton.qml` | Focus look: 3px `accent` ring + halo, scale 1.03 (mirrors today's hover); row wrap at end | focus |
| 04 · Vídeos | `VideosPage.qml` | Grid kept + visible D-pad focus; sorting → dropdown via Menu key | focus, empty, disabled (sort) |
| 05 · Músicas | `MusicPage.qml`, `MusicRow.qml`, `MusicStage.qml` | Square cover rows + "Now listening" band with glass dock over blurred background | focus, loading (covers) |
| 06 · A seguir | `QueuePage.qml`, `EqualizerBars.qml` | Vertical list with focus; current row `accentSoft` + equalizer; per-row actions → context menu (long OK / Menu) | focus, empty |
| 07 · Streams | `NetworkPage.qml`, `SearchField.qml` | URL entry via on-screen keyboard (D-pad); recent streams as a row | focus, error (failed stream → 20) |
| 08 · Histórico | `HistoryPage.qml` | Per-day list with focus + stop position; destructive "clear" → focused dialog (frame 19) | focus, empty |
| 09 · Ajustes | `SettingsPage.qml` | Focusable top tab pills (h72 in prototype; today h38 → 10-foot scale §5/W5); cards per tab; theme switcher **removed** (`2947c04`) | focus, disabled |
| 10 · Reprodução | `SettingsPage.qml` | Playback card (resume, HW decode, skip intro) + player controls + "Network streaming" row (300/1000/3000 ms, android-tv.md) | focus |
| 11 · Som | `SettingsPage.qml` | Audio output card + Equalizer (preset, gain, dialogue boost) | focus |
| 12 · Legendas | `SettingsPage.qml`, `SubOverlay.qml` | Subtitle appearance (size, box, box color swatches, box size) + font & search | focus |
| 13 · Biblioteca | `SettingsPage.qml` | Monitored folders (**SAF on Android** — step-4 deferred item) + metadata/cache | focus, empty |
| 14 · Sistema | `SettingsPage.qml` | System card + storage (cache, free space, backup) | focus |
| 15 · Sobre | `SettingsPage.qml` | Fork identity (icon 96 + license/credits, VideoLAN) + Updates card (fork Ed25519 key, ADR-0005) | focus |
| 16 · Player · vídeo | `PlayerView.qml` | Glass overlay, D-pad transport 72/96/72, HDR badge, title; controls hide ~4 s (`idleHide` kept) | focus, success (playing) |
| 17 · Player · painéis | `PlayerView.qml`, `MediaMenu.qml` | Tracks/subtitles + speed panels as focusable pages (Menu key); speed 0.25–3× | focus |
| 18 · Player · música | `MusicStage.qml` | Cover carousel + glass dock over blurred background; Back returns to list, audio continues (MediaSession — deferred) | focus, loading |
| 19 · Diálogos | `Toast.qml`, `MediaMenu.qml`, dialogs | Destructive confirm = two-step focused dialog; card context menu | error (confirm), focus |
| 20 · Vazios | states of `library.py` + empty-state component | 3 states: empty library, missing file, failed stream — each with CTA | empty, error |
| 21 · Player · buffering | `PlayerView.qml` (overlay) | Glass scrim 0.70, controls hidden, accent spinner + "Carregando…"; D-pad stays active, neutral (no error role) | loading |
| 22 · Busca | `SearchField.qml` + **new results view** (no `SearchPage.qml` exists yet) | Search over local library; grouped results (Videos/Music/History); first row focused | focus, loading, empty (→23) |
| 23 · Busca · sem resultados | same as 22 | No-results state: field focused (accent border + caret), large lupa, recovery hint | empty |

Desktop-only items **out of TV scope** (spec §2): `QuickPlayer.qml`/`PipWindow.qml` (Explorer/PiP),
the desktop HDR scRGB path (`hdroutput`, `RtxLayer.qml` shaders) pending decision at Phase 1, drag &
drop ingestion → system picker intent.

## 5. Cross-cutting workstreams (file-level tasks)

- **W1 · Top bar.** New `TopBar.qml`: 7 tabs (Home · Vídeos · Músicas · A seguir · Histórico ·
  Streams · Ajustes) + Search right; active tab = `text-primary` + `accent` indicator, inactive =
  `text-dim`; LucsLabs prism left → "Sobre"; ~56 px + safe margins; fade over content. Wire in
  `Main.qml` (replace `Sidebar.qml` on TV; `Sidebar.qml` stays for desktop until the desktop-only
  cleanup — step-4 handoff §5.4).
- **W2 · Focus model.** Focus ring component (3 px `accent` + halo, scale 1.03); order: top bar →
  first row → rows top-to-bottom → within row left→right with wrap; **initial focus always visible**;
  `PillButton` TV states: rest / focused (lighter 1.08 + ring) / pressed (scale 0.96) / disabled
  (opacity 0.4 — existing rule). `FocusScope` per page.
- **W3 · Hover → focus conversion (19 files).** `PlayerView.qml` 15, `MusicStage.qml` 12,
  `Sidebar.qml` 11 (replaced by W1), `HistoryPage.qml` 10, `PipWindow.qml` 8 (out of scope),
  `PillButton.qml` 6, `HomePage.qml` 5, `IconButton.qml` 5, `Dropdown.qml` 4, `MediaCard.qml` 4,
  `QueuePage.qml` 4, `SeekBar.qml` 4, `SettingsPage.qml` 4, `MiniSlider.qml` 2, `MediaMenu.qml` 2,
  `NetworkPage.qml` 2, `MusicRow.qml` 3, `QuickPlayer.qml` 2 (out of scope), `SkipButton.qml` 2.
  Rule: no action available only on hover; hover-only affordances (`Tip` on hover) get a Menu-key
  equivalent.
- **W4 · Key map.** Arrows navigate · OK open/play · Back leave player/close controls · Menu context
  · remote media keys (play/pause, ±seek). Player: OK play/pause, left/right ±10 s with time overlay,
  up/down volume, Menu opens panels. ~40 desktop shortcuts collapse into this map. Seek bar becomes
  focusable (OK opens scrubber with preview).
- **W5 · 10-foot scale.** Canvas 1920×1080; overscan-safe margins ~5% (≈96 px horizontal / 54 px
  vertical); minimum type ~24 px equivalent (today 12–13 px); **targets ≥56 px**. Note: spec §2 draft
  said "≥48 px" — the binding rule is ≥56 px (`android-tv.md` guidelines + requirements); the spec
  line should be amended in a docs pass (logged in `docs/STATUS.md`). Interacts with `uiScale`
  (70–100%) and the frozen type scale.
- **W6 · Tokens.** `theme.py` (dark-only since S1a) is the single source; semantic tokens per spec §4
  (`surface/*`, `text/*`, `accent/primary #FF7A2F`, `status/*`). **No loose hex in QML.** Frozen
  contrast flags (on-accent 2.60:1, faint 3.31–3.63:1) stay **pending user approval — never changed
  without it** (RN-04).

## 6. Execution order (when the toolchain exists)

Follows the phases in `docs/android-tv.md`:

1. **Phase 1 — navigation (frames 02–08):** W1+W2+W4+W5 core; Home/Vídeos/Músicas/A seguir/Streams/
   Histórico navigable by remote. Gate: each frame reachable and screenshot-matched.
2. **Phase 2 — media (frames 10–12 settings rows used by player, 16–18, 21):** libVLC Android, HW
   decode, buffering overlay. (Depends on step-4 deferred items.)
3. **Phase 3 — settings (frames 09–15):** tab pills + cards.
4. **Phase 4 — dialogs/empty/search (frames 19, 20, 22, 23).**

## 7. Verification & handoff (deferred)

- **Screenshots:** per-frame offscreen capture at 1920×1080 vs `design/baseline/dark/*.png`
  (`census.json`), on the emulator (phase gates above).
- **qmllint policy:** baseline **diff**, never raw counts — run before/after a change, strip
  `:line:col:`, compare the multiset of messages (method demonstrated in §3). Python-injected
  contexts make raw output unusable.
- **Tests:** logic-level tests keep running here (`pytest`, 34 pass); QML component tests once the
  engine renders headless.
- **Performance RNFs:** cold start ≤3 s, focus response ≤16 ms, 1080p HW decode — measured on
  device/emulator only (requirement: `docs/01-requisitos.md`).
- **Build:** via the S0.1 toolchain handoff in `docs/04-backend.md` §5 (SDK + JDK 17 + Gradle 8.x
  wrapper + Qt for Android/p4a).

## 8. Exit-criteria mapping (honest)

| Criterion (skill) | Status here |
|---|---|
| Screens per prototype, verified by screenshot | **Deferred** (no render/toolchain) — plan + baseline diff protocol ready (§4, §7) |
| Tests passing | pytest 34 green; QML change verified by qmllint baseline diff (§3) |
| Lint | qmllint baseline-diff method established; raw counts unusable (noisy contexts) — policy in §7 |
| Build passing | **Deferred** (S0.1 toolchain) |
| Performance RNFs measured | **Deferred** (needs device/emulator) |

- [x] User approved the adjusted scope (groundwork + handoff) on 2026-12-14.
