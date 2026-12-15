# Refrata4TV — Android TV port

Fork of [Refrata](https://github.com/LucsLabsStudios/refrata) (GPL-3.0, © LucsLabs Studios) adapted
for Android TV with D-pad navigation and a 10-foot UI. This document is the port plan; the visual
prototype lives in Figma ("fork project", page `03 · Telas`, frames 02–23). The full design proposal
is in [`fork-project-spec.md`](fork-project-spec.md).

> The prototype UI is localized in Portuguese (pt-BR): screenshots and Figma node names keep the
> pt-BR literals. Documentation prose is English.

## Strategy (decided 2026-12-12): option A — PySide6-android

Keeps the existing stack: PySide6 6.8.1 + QML (`src/refrata/ui/`), VLC engine
(`src/refrata/engine.py`), semantic theme (`src/refrata/theme.py`). Least rewrite possible and
reuses the design system mapped in the prototype (tokens, pills, cards, tabs).

**Known risks**

1. PySide6 Android wheels are not published officially — packaging requires a Qt for Android build
   of our own or a python-for-android recipe (phase 0.1).
2. libVLC on Android as media backend (`vlcpath.py` / `engine.py`): HW decode and AV1 depend on the
   Android VLC build.
3. D-pad / 10-foot parity: the current QML is desktop (mouse/keyboard); focus and navigation are
   built on top of it (phase 1).
4. Ed25519 updater: fork releases require their own key (`ed25519.py`); never reuse the upstream
   key.

## Phases

| Phase | Scope | Done when |
|---|---|---|
| 0 · Skeleton | `packaging/android/` (gradle + TV manifest + activity shell), this doc | project opens in Android Studio; manifest declares leanback |
| 0.1 · Toolchain | Qt for Android or p4a: PySide6 + QML run on an ARM emulator | `Main.qml` renders in the emulator |
| 1 · TV navigation | D-pad focus, horizontal rails, ≥56px targets, 10-foot scale | frames 02–08 navigable by remote |
| 2 · Media | libVLC Android, HW decode, **AV1 default** (unavailable codecs faint), **Chromecast** in player | frames 10–12 and 16–18 functional |
| 3 · TV settings | ports of screens 09–15 (tabs + cards), updater with own key | frames 09–15 functional |

## Prototype → code mapping

Frame names keep the pt-BR literals: they are Figma node identifiers.

| Figma frame | QML source | Port note |
|---|---|---|
| 02–03 · Home | `HomePage.qml`, `Shelf.qml` | rows → horizontal rails with focus |
| 04 · Vídeos / 05 · Músicas | `VideosPage.qml`, `MusicPage.qml` | grid/rows with `FocusScope` |
| 06 · A seguir / 07 · Streams / 08 · Histórico | `QueuePage.qml`, `NetworkPage.qml`, `HistoryPage.qml` | lists with D-pad |
| 09–15 · Ajustes | `SettingsPage.qml` | tab pills h72 + cards; content per tab |
| 16–18 · Players | `PlayerView.qml`, `MusicStage.qml` | transport 72/96/72; Chromecast; speed slider 0.25–3× |
| 19 · Diálogos | `Toast.qml`/menus | confirm destructive with two steps |
| 20 · Vazios | states of `library.py` | 3 states with CTA |
| 21 · Player · buffering | `PlayerView.qml` (overlay) | loading state: glass scrim + spinner, controls hidden |

## UI guidelines inherited from the prototype

- Semantic tokens from `theme.py` (bg/surface/text/accent/status); no loose hex.
- Touch/focus targets ≥56px; progressive spacing 4/8pt; one primary CTA per screen.
- WCAG AA+ contrast: text ≥4.5:1, components ≥3:1; state never by color alone.
- Brand: the fork icon (play-prism with Brasa→amber refraction) only in top bars and identity
  slots; never recolor the original prism; "LucsLabs Studios" credit visible.

## Network buffering (streaming)

Settings › Playback › "Network streaming" (`Streaming de rede` in pt-BR), segmented:
Auto/Light/Standard/Heavy.

- libVLC mapping: media option `:network-caching=<ms>` — Light=300, Standard=1000, Heavy=3000,
  Auto=omitted (VLC default). Applied when media opens; QSettings `streaming/network-caching`.
- Loading state: prototype frame `21 · Player · buffering` (controls hidden, glass scrim 0.70,
  accent spinner + "Loading…" (`Carregando…`)); on Android TV, an equivalent overlay over the
  SurfaceView, D-pad stays active, no status-error role (neutral loading role).
- v2 out of scope: adaptive cache on stall, stream hint on the Streams screen.

## Subtitles: background box color and size (2026-12-13)

In Settings › Subtitles › "Subtitle appearance" (`Aparência da legenda`), beyond "Background box"
(`Caixa de fundo`: None/Box/Half):

- "Box color" (`Cor da caixa`): swatches black/white/carbon/graphite (color of the background
  behind the subtitle text); faint ring on the swatches for legibility over the card.
- "Box size" (`Tamanho da caixa`): percent slider (extension/padding of the background around the
  text).

Mapping (port): color and padding are applied by the subtitle renderer in the player (ASS/SSA style
or Qt overlay, per the fork's implementation). QSettings persistence `subtitles/background-color`
and `subtitles/background-size`. "Background box" controls presence/opacity; color and size are
orthogonal (applied while the box is on).