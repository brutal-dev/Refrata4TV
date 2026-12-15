<div align="center">

<img src="src/refrata/resources/brand/refrata4tv-symbol.svg" alt="Refrata4TV" width="128" height="108">

# Refrata4TV

**O player Refrata reconstruído para Android TV: navegação por D-pad, interface 10-foot e o motor
do VLC — com decodificação AV1 por hardware e Chromecast como cidadãos de primeira classe.**

Um fork do [Refrata](https://github.com/LucsLabsStudios/refrata) (GPL-3.0, © LucsLabs Studios),
redesenhado do modelo desktop mouse-e-teclado para o modelo de console de sala: navegação por top
bar, anel de foco no lugar de hover, margens overscan-safe e alvos ≥56 px.

[![Licença: GPL-3.0](https://img.shields.io/github/license/brutal-dev/Refrata4TV?color=3E91FF&label=licen%C3%A7a)](LICENSE)
[![Fork de: Refrata 2.2.1](https://img.shields.io/badge/fork%20de-Refrata%202.2.1-FF7A2F)](https://github.com/LucsLabsStudios/refrata)
[![Alvo: Android TV](https://img.shields.io/badge/alvo-Android%20TV%20%2F%20Google%20TV-555)](docs/android-tv.md)

[Proposta](docs/fork-project-spec.md) · [Plano de port](docs/android-tv.md) · [Marca](docs/brand.md) · [English](README.md)

</div>

![A home do Refrata4TV numa TV: banner hero, linhas focáveis e o ícone do prisma na top bar](design/baseline/dark/02-home.png)

## Status

O Refrata4TV está na **fase de design e port**. A interface completa de TV está prototipada no
Figma — 23 telas em 1920×1080, tema escuro congelado como único baseline de revisão (o modo claro
foi removido em 2026-12-14) —, a estratégia de port está decidida (PySide6-android sobre o stack QML/VLC existente) e
a primeira fase de engenharia (toolchain Android em emulator) está na fila. Nada é distribuído em
lojas ainda.

- **Protótipo:** 23 telas (02–23) na página `03 · Telas` do Figma; capturas e census de paleta por
  tela vivem em [`design/baseline/dark/`](design/baseline/dark/).
- **Port:** PySide6 6.8.1 + QML (`src/refrata/ui/`), engine VLC (`src/refrata/engine.py`) e tema
  semântico (`src/refrata/theme.py`) são mantidos — ver [`docs/android-tv.md`](docs/android-tv.md).
- **Base desktop:** o Refrata upstream 2.2.1 continua a referência de engine, codecs e i18n; o fork
  carrega seu próprio design system e sua própria chave de atualização.

> A documentação técnica (`docs/`) está em inglês; este README é o espelho em português. As capturas
  e a UI do protótipo mostram a localização pt-BR.

## O que o projeto vai oferecer

| Área | O que tem |
|---|---|
| **UI de sala** | Navegação por top bar (Início · Vídeos · Músicas · A seguir · Streams · Histórico · Ajustes), anel de foco D-pad (accent + escala), rails e grades navegáveis sem ponteiro, margens overscan-safe, alvos ≥56 px, escala tipográfica 10-foot |
| **Telas** | Home com hero + linhas focáveis · grade de vídeos · linhas de músicas com dock "ouvindo agora" · fila · entrada de streams com teclado de TV · histórico agrupado por dia · ajustes em 7 abas · players de vídeo e música · estado de buffering · busca na biblioteca · diálogos · estados vazios — 23 telas |
| **Reprodução** | Engine libVLC herdado do Refrata: decodificação por hardware, HDR10/HDR10+/HLG com badge, retomar de onde parou, controle de velocidade, capítulos, fila |
| **AV1 em primeiro** | AV1 como codec padrão com o seletor MediaCodec completo (Auto/AV1/VP9/HEVC/H.264/MPEG-2/VC-1), codecs indisponíveis em faint; chip de codec na linha de meta do player |
| **Chromecast** | Botão de cast dedicado no player e seletor de dispositivo nos ajustes (descoberta DIAL/Cast), com fallback de stream direto quando não há device |
| **Buffering de rede** | Presets `Streaming de rede` Auto/Leve/Padrão/Pesado mapeados ao `network-caching` do libVLC (300/1000/3000 ms) e um estado de carregamento dedicado sobre o vídeo |
| **Legendas** | Busca OpenSubtitles, atraso e caixa de fundo configurável: cor (preto/branco/carbono/grafite) e tamanho (slider percentual) |
| **Biblioteca e rede** | Varredura de pastas com miniaturas e durações, streams via yt-dlp, HTTP/HLS/RTSP/RTMP/SMB, playlists M3U/PLS/XSPF |
| **Áudio** | Escolha de saída, normalização, equalizador e passthrough herdados do engine desktop |
| **Temas** | Escuro apenas (baseline congelado); o tema claro quente foi removido em 2026-12-14; só tokens semânticos, contraste auditado nó a nó contra WCAG AA+ |
| **Atualizações** | Updater interno com a chave Ed25519 **própria do fork** — a chave do upstream nunca é reutilizada |

## O ícone novo

A marca do fork mantém o prisma do Refrata — a luz que entra e refrata em espectro quente — e o
coloca dentro de uma **TV de LED minimalista**: corpo arredondado com bezel fino, pé central, o
prisma de play em Brasa `#FF7A2F` com glow Brasa suave e o feixe refratado saindo Brasa→âmbar à
direita. Master vetorial em
[`src/refrata/resources/brand/refrata4tv-symbol.svg`](src/refrata/resources/brand/refrata4tv-symbol.svg)
(variantes 256/96/48 rasterizadas dele). Vive em todas as top bars e slots de identidade, nunca é
recolorido; Brasa persiste como único acento de marca. Regras em [`docs/brand.md`](docs/brand.md).

## Galeria do protótipo

<table>
  <tr>
    <td><img src="design/baseline/dark/04-videos.png" alt="Grade de vídeos com anel de foco D-pad"></td>
    <td><img src="design/baseline/dark/12-legendas.png" alt="Ajustes de legendas com cor e tamanho da caixa de fundo"></td>
  </tr>
  <tr>
    <td><img src="design/baseline/dark/16-player-video.png" alt="Player de vídeo com controles de vidro e badge HDR"></td>
    <td><img src="design/baseline/dark/21-player-buffering.png" alt="Estado de buffering sobre o vídeo"></td>
  </tr>
</table>

## Roadmap

| Fase | Escopo | Pronto quando |
|---|---|---|
| 0 · Esqueleto | `packaging/android/` (gradle + manifest TV + shell de activity) | projeto abre no Android Studio; leanback declarado |
| 0.1 · Toolchain | Qt for Android ou python-for-android: PySide6 + QML em emulator ARM | `Main.qml` renderiza no emulator |
| 1 · Navegação TV | foco D-pad, rails horizontais, alvos ≥56 px, escala 10-foot | telas 02–08 navegáveis por controle |
| 2 · Mídia | libVLC Android, HW decode, AV1 default, Chromecast no player | telas 10–12 e 16–18 funcionais |
| 3 · Ajustes TV | ports das telas 09–15 (tabs + cards), updater com chave do fork | telas 09–15 funcionais |

## Estrutura do projeto

```
Refrata4TV/
├── src/refrata/          Pacote da aplicação upstream (UI QML, engine VLC, tema semântico)
│   └── resources/brand/  Assets de marca, incl. refrata4tv-symbol.svg (master do ícone do fork)
├── design/               Baselines do protótipo Figma (capturas dark + census)
├── docs/                 Proposta do fork, plano de port, marca e guias de desenvolvimento upstream
├── native/               Módulo Rust/C++ herdado do upstream (quadros, RTX, HDR10+)
├── packaging/            Instaladores e (futuro) pacote Android
├── site/                 Assets do site upstream
└── tests/                Suítes de teste upstream
```

## Documentação

| Guia | Conteúdo |
|---|---|
| [Proposta do fork](docs/fork-project-spec.md) | Design system, inventário de telas, modelo de navegação, ícone do fork, prioridades AV1/Chromecast, log de decisões |
| [Port para Android TV](docs/android-tv.md) | Estratégia, fases, mapeamento protótipo→código, features de TV |
| [Marca](docs/brand.md) | Conceito do prisma, ícone Refrata4TV, paleta e regras de assets |
| [Guia de desenvolvimento](docs/development.md) | Rodar pelo código, testes, empacotamento (upstream) |
| [Arquitetura](docs/architecture.md) | Módulos e o caminho do vídeo (upstream) |

## Atribuição e licença

O Refrata4TV é um fork livre sob a [GNU GPL 3.0](LICENSE) do Refrata © LucsLabs Studios; mudanças são
marcadas e o prisma da marca nunca é recolorido. "VLC" é marca da VideoLAN — este projeto é
independente e sem vínculo com a VideoLAN. O fork carrega sua própria chave Ed25519 de atualização;
a chave do upstream nunca é reutilizada. Downloads desktop e histórico de lançamentos vivem upstream.
O fork Android TV e sua adaptação são desenvolvidos por [@brutal-dev](https://github.com/brutal-dev).