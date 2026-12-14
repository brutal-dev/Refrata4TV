# Refrata4TV — Port para Android TV

Fork do [Refrata](https://github.com/LucsLabsStudios/refrata) (GPL-3.0, © LucsLabs Studios) adaptado
para Android TV com navegação D-pad e UI 10-foot. Este documento é o plano de port; o protótipo
visual vive no Figma ("fork draft", página 03 · Telas, frames 02–21). A proposta de design completa
está em [`fork-draft-spec.md`](fork-draft-spec.md).

## Estratégia (decidida 2026-12-12): opção A — PySide6-android

Mantém o stack existente: PySide6 6.8.1 + QML (`src/refrata/ui/`), engine VLC
(`src/refrata/engine.py`), tema semântico (`src/refrata/theme.py`). Menor reescrita possível e
reaproveita o design system mapeado no protótipo (tokens, pills, cards, tabs).

**Riscos conhecidos**

1. Wheels PySide6 para Android não são publicadas oficialmente — o empacotamento exige build
   próprio do Qt for Android ou receita python-for-android (Fase 0.1).
2. libVLC no Android como backend de mídia (`vlcpath.py` / `engine.py`): decodificação HW e AV1
   dependem do build do VLC Android.
3. Paridade D-pad / 10-foot: o QML atual é desktop (mouse/teclado); foco e navegação são
   construídos sobre ele (Fase 1).
4. Updater Ed25519: releases do fork exigem chave própria (`ed25519.py`); nunca reutilizar a
   chave do upstream.

## Fases

| Fase | Escopo | Critério de pronto |
|---|---|---|
| 0 · Esqueleto | `packaging/android/` (gradle + manifest TV + shell de activity), este doc | Projeto abre no Android Studio; manifest declara leanback |
| 0.1 · Toolchain | Qt for Android ou p4a: PySide6 + QML rodam em emulator ARM | `Main.qml` renderiza no emulator |
| 1 · Navegação TV | foco D-pad, rails horizontais, alvos ≥56px, escala 10-foot | Frames 02–08 navegáveis por controle |
| 2 · Mídia | libVLC Android, HW decode, **AV1 default** (codecs indisponíveis faint), **Chromecast** no player | Frames 10–12 e 16–18 funcionais |
| 3 · Ajustes TV | ports das telas 09–15 (tabs + cards), updater com chave própria | Frames 09–15 funcionais |

## Mapeamento protótipo → código

| Frame Figma | Fonte QML | Nota de port |
|---|---|---|
| 02–03 · Home | `HomePage.qml`, `Shelf.qml` | linhas → rails horizontais com foco |
| 04 · Vídeos / 05 · Músicas | `VideosPage.qml`, `MusicPage.qml` | grade/linhas com `FocusScope` |
| 06 · A seguir / 07 · Streams / 08 · Histórico | `QueuePage.qml`, `NetworkPage.qml`, `HistoryPage.qml` | listas com D-pad |
| 09–15 · Ajustes | `SettingsPage.qml` | tabs pills h72 + cards; conteúdo por aba |
| 16–18 · Players | `PlayerView.qml`, `MusicStage.qml` | transporte 72/96/72; Chromecast; slider de velocidade 0.25–3× |
| 19 · Diálogos | `Toast.qml`/menus | confirmar destrutiva com duplo passo |
| 20 · Vazios | estados de `library.py` | 3 estados com CTA |
| 21 · Player · buffering | `PlayerView.qml` (overlay) | estado de loading: scrim glass + spinner, controles ocultos |

## Diretrizes de UI herdadas do protótipo

- Tokens semânticos de `theme.py` (bg/surface/text/accent/status); nada de hex solto.
- Alvos de toque/foco ≥56px; espaçamento progressivo 4/8pt; um CTA primário por tela.
- Contraste WCAG AA+: texto ≥4.5:1, componentes ≥3:1; estado nunca só por cor.
- Marca: ícone do fork (play-prism com refração Brasa→âmbar) apenas em top bars e slots de
  identidade; nunca recolorir o prisma original; crédito "LucsLabs Studios" visível.

## Buffering de rede (streaming)

Configuração em Ajustes › Reprodução › `Streaming de rede` (segmented: Auto/Leve/Padrão/Pesado).

- Mapeamento libVLC: media option `:network-caching=<ms>` — Leve=300, Padrão=1000, Pesado=3000,
  Auto=omitido (default do VLC). Aplicada na abertura da mídia; QSettings `streaming/network-caching`.
- Estado de carregamento: frame `21 · Player · buffering` do protótipo (controles ocultos, scrim
  glass 0.70, spinner accent + `Carregando…`); no player Android TV, overlay equivalente sobre o
  SurfaceView, D-pad permanece ativo, sem uso de status-error (role neutro de loading).
- v2 fora do escopo: cache adaptativo em stall, hint de stream na tela Streams.

## Legendas: cor e tamanho da caixa de fundo (2026-12-13)

Em Ajustes › Legendas › "Aparência da legenda", além de "Caixa de fundo" (Nenhuma/Caixa/Half):

- "Cor da caixa": swatches Preto/Branco/Carbono/Grafite (cor do fundo atrás do texto da legenda);
  anel text-faint nos swatches para legibilidade sobre o card.
- "Tamanho da caixa": slider percentual (extensão/padding do fundo ao redor do texto).

Mapeamento (port): cor e padding são aplicados pelo renderizador de legendas no player (estilo
ASS/SSA ou overlay Qt, conforme a implementação do fork). Persistência QSettings
`subtitles/background-color` e `subtitles/background-size`. "Caixa de fundo" controla
presença/opacidade; cor e tamanho são ortogonais (aplicados com a caixa ativa).