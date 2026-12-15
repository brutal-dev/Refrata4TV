# 01 — Requirements (Refrata4TV)

> **Status:** draft for approval (step 1 of the SDLC pipeline).
> **Sources:** interview rounds 1–3 (2026-12-14), `docs/android-tv.md`, `docs/fork-draft-spec.md`,
> `README.md`, upstream Refrata v2.2.1 code (`src/refrata/`). Prototype: 22 locked dark frames
> (Figma page `03 · Telas`, frames 02–23) + `01 · Tokens`; captures in `design/baseline/dark/`.
> **Language:** documentation prose is English; pt-BR UI literals appear in code spans.

## 1. Overview

**Problem.** Refrata (GPL-3.0, © LucsLabs Studios) is a desktop media player (video + music, VLC
engine). Its users watch their library on living-room TVs, but the desktop UI is mouse/keyboard
oriented and there is no Android TV build.

**Objective.** Deliver **Refrata4TV**: an Android TV fork of Refrata with D-pad navigation, a
10-foot dark-only interface, the inherited libVLC engine, and **AV1 decoding + Chromecast as
first-class priorities** — while preserving the upstream license, history and credits.

**Platform.** Android TV / Google TV, min API 24 (Android 7.0), target API 34 (Android 14), 1920×1080
reference canvas, ARM. Distribution for v1: **sideloading APK** (no store submission).

**Stack (decided).** Option A — PySide6-android over the existing stack: PySide6 6.8.1 + QML
(`src/refrata/ui/`), libVLC engine (`src/refrata/engine.py`), semantic theme (`src/refrata/theme.py`).

## 2. Users

| User | Context |
|---|---|
| Viewer/listener on a TV | Living room, 10-foot distance, D-pad remote only; wants their Refrata library (videos, music, streams, history) playable on the big screen |
| Sideload enthusiast | Installs APKs manually (USB/adb); accepts GitHub Releases as update source; expects GPL fork credits |
| Fork maintainer (you) | Ships releases, keeps upstream attribution, evolves the fork on branch `main` (the TV-only tree; A2, revised 2026-12-15) |

## 3. Scope

**v1 = plan phases 0, 0.1, 1 and 2** (`docs/android-tv.md`): Android skeleton + toolchain, TV
navigation (frames 02–08), playback (frames 10–12, 16–18) and states/dialogs (frames 19–21).

| In v1 | Out of v1 |
|---|---|
| Top-bar TV navigation, D-pad focus model, 10-foot UI (frames 02–08) | Full settings tabs 09, 13–15 and search 22–23 — **important, non-blocking** (phase 3) |
| Video/music players, transport, panels (frames 16–18) | Auto-updater with the fork key — **deferred to after v1** (decision 2026-12-14); the Updates card becomes a releases link/placeholder |
| AV1 default + MediaCodec selector, HW decode | Light theme — removed from the project (2026-12-14); dark-only |
| Chromecast (cast button, device picker, DIAL discovery) | AI subtitles (Whisper) — out of TV scope (TV SoC cannot run it) |
| Network buffering presets + buffering state (frames 10, 21) | PiP / Explorer / desktop integrations (QuickPlayer, tray, MPRIS, Windows media keys) |
| Subtitles: OpenSubtitles search + appearance (box color/size) | Desktop packaging (`site/`, Windows installer/MSIX, upstream workflows) — removed from the TV branch |
| Dialogs, empty/error states (frames 19–20) | Adaptive cache on stall, stream hint on the Streams screen (v2 per `docs/android-tv.md`) |
| Library ingestion (file picker + monitored folders) and search as non-blocking | Chromecast **receiver app** (full Cast SDK path) — DIAL sender path first |

Priorities: **Must** (obrigatório) · **Should** (importante) · **Could** (desejável).

## 4. Functional requirements

### Platform & distribution

**RF-01 — Install & launch (Must).** The app installs from a sideloaded APK on Android TV
(API ≥ 24), declares the leanback launcher category and appears in the TV app list/row.
- *Dado* um APK v1 instalado em um Android TV (API ≥ 24) · *Quando* o usuário abre o Refrata4TV
  pelo launcher · *Então* o app abre na Home com o primeiro alvo focável visível, dentro do tempo
  de RNF-01.

**RF-02 — Dark-only UI (Must).** The app renders exclusively with the frozen dark palette; no
theme switch exists anywhere in the UI (the "Tema" row was removed from Ajustes › Geral, decision
(l); the light theme was removed from the project, decision k).
- *Dado* qualquer tela do app · *Quando* o usuário procura opções de tema/aparência · *Então* não
  existe seletor de tema e a UI permanece no tema escuro congelado (baseline `design/baseline/dark/`).

### Navigation & TV UI (phase 1 — frames 02–08)

**RF-03 — Top-bar navigation (Must).** Top bar with tabs Home · Videos · Music · Up next · History ·
Streams · Settings plus a search icon on the right; the active tab shows its indicator; Back on the
first tab leaves the app.
- *Dado* o app aberto · *Quando* o usuário navega com setas esquerda/direita na barra superior ·
  *Então* o foco move entre as abas, a aba ativa é indicada visualmente e o conteúdo correspondente
  abre com OK.

**RF-04 — D-pad & media keys (Must).** Full remote control: arrows navigate, OK opens/plays, Back
goes back/exits, Menu opens context actions; remote media keys (play/pause, seek forward/back)
control playback.
- *Dado* um dispositivo com controle remoto TV · *Quando* o usuário usa setas/OK/Back/Menu ou as
  teclas de mídia · *Então* cada tecla produz exatamente o comportamento mapeado (navegação, abrir,
  voltar, contexto, play/pause, seek), sem dependência de mouse ou teclado físico.

**RF-05 — Focus model (Must).** Every screen entry shows an initial visible focus; focus = 3px
accent ring + scale 1.03; no action is available only on hover; all interactive targets are
≥56×56 px (transparent hit areas allowed); overscan-safe margins (~5% of each edge).
- *Dado* qualquer tela 02–08 · *Quando* a tela é exibida · *Então* há um alvo focável visível sem
  interação prévia, e todo alvo interativo ocupa ≥56×56 px dentro da área segura.

**RF-06 — Home (Must).** Hero banner "Continue watching" with accent progress + focusable
horizontal rails (Recently played, Recently added, To listen); OK on the hero resumes the last item
from its saved position.
- *Dado* biblioteca com itens reproduzidos · *Quando* o usuário abre a Home e pressiona OK no hero ·
  *Então* a mídia retoma da posição salva (histórico `pos`) no player de vídeo.

**RF-07 — Videos (Must).** 16:9 card grid with D-pad focus, a sorting control and play-on-OK.
- *Dado* vídeos na biblioteca · *Quando* o usuário navega à grade de Vídeos e pressiona OK em um
  card · *Então* o vídeo abre em tela cheia no player; a ordenação pode ser alterada pelo controle
  de sorting sem sair da tela.

**RF-08 — Music (Must).** Square cover rows + "Now listening" band; playback continues in the
background via MediaSession when leaving the screen; Back returns to the list with the music
playing.
- *Dado* músicas na biblioteca · *Quando* o usuário inicia uma música e navega para outra tela ·
  *Então* a reprodução continua em segundo plano (MediaSession ativo) e voltar à tela de Músicas
  mostra a faixa atual.

**RF-09 — Up next / queue (Must).** Vertical list with the current item highlighted (accent-soft
background + equalizer bars), per-row actions via context menu (Menu/long OK), shuffle/repeat/clear.
- *Dado* uma fila de reprodução · *Quando* o usuário abre "A seguir" · *Então* o item atual está
  destacado, cada linha expõe ações por menu de contexto e shuffle/repeat/clear funcionam pelo
  D-pad.

**RF-10 — Streams (Must).** URL entry via on-screen keyboard (D-pad), recent streams list,
play-on-OK; supported inputs: HTTP/HLS/RTSP/RTMP/SMB (engine) and yt-dlp site resolution.
- *Dado* o usuário em "Streams" · *Quando* digita/cola uma URL com o teclado na tela e confirma ·
  *Então* o stream toca no player e a URL entra na lista de recentes; streams de sites suportados
  por yt-dlp são resolvidos e reproduzidos.

**RF-11 — History (Must).** List grouped by day showing the stop position ("Stopped at …"),
play-on-OK resumes; "Clear all" is destructive and requires double confirmation via a focused
dialog (frame 19).
- *Dado* histórico com itens · *Quando* o usuário pressiona OK em uma entrada · *Então* a mídia
  retoma da posição registrada; *e quando* aciona "Limpar histórico" · *então* a limpeza só ocorre
  após a segunda confirmação no diálogo focado.

### Playback (phase 2 — frames 10–12, 16–18)

**RF-12 — Video player overlay (Must).** Glass overlay over the video: focusable seek bar,
transport cluster (−10 s / play / +10 s, 72/96/72), title, HDR badge and codec chip; controls
appear on any D-pad key and hide after ~4 s without interaction.
- *Dado* um vídeo em reprodução · *Quando* o usuário pressiona qualquer tecla do D-pad · *Então* os
  controles surgem sobre o vídeo (vidro) e somem após ~4 s de inatividade; a barra de seek é
  focável e o chip de códec/HDR reflete o conteúdo em reprodução.

**RF-13 — Player panels (Must).** Menu opens focusable panels: tracks, subtitles, speed
(0.25–3× slider), audio and EQ.
- *Dado* o player de vídeo ativo · *Quando* o usuário pressiona Menu · *Então* os painéis
  (faixas, legendas, velocidade 0.25–3×, áudio, EQ) abrem como páginas focáveis e as alterações se
  aplicam à reprodução atual.

**RF-14 — Codec policy (Must).** AV1 is the default decode preference; the selector offers
Auto | AV1 | VP9 | HEVC | H.264 | MPEG-2 | VC-1; availability comes from the device
`MediaCodecList` and unavailable codecs render faint/disabled (never silently).
- *Dado* o card "Decodificação & Chromecast" · *Quando* o device não possui decoder para um códec ·
  *Então* a opção aparece desabilitada/faint com a legenda "Cinza = indisponível neste dispositivo"
  e não pode ser selecionada; AV1 vem selecionado por padrão quando disponível.

**RF-15 — Hardware decode (Must).** libVLC on Android decodes with hardware acceleration
(`avcodec-hw` with AV1 preference); 1080p plays HW-decoded when the device supports the codec
(RNF-03); a CPU-only fallback is announced, not silent.
- *Dado* um vídeo 1080p com códec suportado por HW no device · *Quando* a reprodução inicia ·
  *Então* a decodificação é por hardware; *e quando* só há fallback em CPU · *então* o app informa
  que está decodificando em software.

**RF-16 — Chromecast (Must).** Dedicated cast button on the player action row; device picker on the
"Decodificação & Chromecast" settings card; discovery via DIAL on the local network.
- *Dado* um dispositivo Cast/Chromecast na mesma rede · *Quando* o usuário aciona o botão de cast
  no player · *Então* o aparelho é descoberto via DIAL e o stream é enviado ao dispositivo
  escolhido; sem dispositivo descoberto, o cast não inicia e o app informa (fallback direto = RF-27).

**RF-17 — Network buffering (Must).** Segmented Auto | Leve (300 ms) | Padrão (1000 ms) | Pesado
(3000 ms) mapped to libVLC `:network-caching` (Auto = omitted/VLC default); applied when media
opens; persisted in settings (`streaming/network-caching`).
- *Dado* o card "Reprodução" · *Quando* o usuário escolhe um preset de "Streaming de rede" e abre um
  stream de rede · *Então* o cache de rede aplicado é o do preset (300/1000/3000 ms; Auto = padrão
  VLC) e a escolha persiste entre sessões.

**RF-18 — Buffering state (Must).** Frame 21 state: glass scrim 0.70 over the video, controls
hidden, accent spinner + "Carregando…", D-pad stays active.
- *Dado* um stream de rede carregando · *Quando* o buffer não está pronto · *Então* o estado de
  buffering aparece conforme o frame 21 (scrim + spinner + "Carregando…") e o D-pad continua
  responsivo; ao carregar, os controles voltam ao normal.

**RF-19 — Subtitles (Must).** OpenSubtitles search (explicit user action), delay and
font/language settings; appearance: size, text color, background box (None/Box/Half), box color
(black/white/carbon/graphite swatches) and box size (percent slider); persisted
(`subtitles/background-color`, `subtitles/background-size`).
- *Dado* um vídeo com legendas · *Quando* o usuário busca legendas (OpenSubtitles) e ajusta
  aparência no card "Legendas" · *Então* a busca só dispara por ação explícita do usuário, a caixa
  de fundo aplica cor/tamanho escolhidos e as preferências persistem.

**RF-20 — Music stage (Must).** Frame 18: cover carousel + glass dock over a blurred background;
transport and queue actions reachable by D-pad.
- *Dado* uma música em reprodução · *Quando* o usuário abre o palco de música · *Então* a capa gira
  em carrossel sobre fundo desfocado com dock de vidro, e transporte/fila operam pelo D-pad.

**RF-21 — Media ingestion & library (Must).** Media is added via the system file picker
(`ACTION_VIEW`/`OPEN_DOCUMENT`) and monitored folders; the library scans and indexes videos/music
with thumbnails and durations (inherited `library.py` behavior), adapted to Android storage.
- *Dado* midia em armazenamento acessível ao app · *Quando* o usuário adiciona uma pasta monitorada
  ou abre um arquivo pelo seletor do sistema · *Então* o indexação ocorre (thumbs + durações) e os
  itens aparecem nas telas correspondentes (Vídeos/Músicas/Home).

### States & dialogs (frames 19–21)

**RF-22 — Destructive confirmation (Must).** Destructive actions (clear history, clear all,
remove) require a focused dialog with double confirmation (frame 19); card context menus are
focusable.
- *Dado* uma ação destrutiva disponível · *Quando* o usuário a aciona · *Então* um diálogo focado
  exige confirmação em duas etapas antes de executar; cancelar mantém o estado intacto.

**RF-23 — Empty & error states (Must).** Frame 20 states: empty library, missing file, failed
stream — each with a recovery CTA; a failed stream offers retry.
- *Dado* biblioteca vazia, arquivo ausente ou stream que falha · *Quando* o usuário chega ao estado ·
  *Então* a tela correspondente ao frame 20 é exibida com CTA de recuperação (ex.: adicionar
  mídia/retentar) e o app não trava.

### Settings & search (phase 3 — important, non-blocking)

**RF-24 — Full settings (Should).** Settings tabs Geral · Reprodução · Som · Legendas · Biblioteca ·
Sistema · Sobre (frames 09, 13–15) with cards exactly as designed: playback controls, sound/EQ,
subtitle appearance, monitored folders + metadata/cache, system/logs/storage, and the About card
with fork identity and credits.
- *Dado* o usuário em Ajustes · *Quando* navega pelas 7 abas · *Então* cada aba exibe os cards do
  frame correspondente (09–15) funcionais pelo D-pad, com persistência das preferências.

**RF-25 — Library search (Should).** Frames 22–23: search field + results grouped by type
(Vídeos/Músicas/Histórico) with counts, first row focused; no-results state with recovery hint
(Ajustes › Biblioteca); Back clears and closes.
- *Dado* a busca aberta · *Quando* o usuário digita um termo · *Então* os resultados agrupados por
  tipo aparecem com contagens e a primeira linha focada; *e quando* não há resultados · *então* o
  estado do frame 23 aparece com dica de recuperação.

**RF-26 — Auto-updater (Could — post-v1).** In-app updater with the fork's **own Ed25519 key** via
GitHub Releases (frame 15 "Updates" card). Deferred past v1 (decision 2026-12-14); in v1 the card
is a releases link/placeholder.
- *Dado* uma release publicada no GitHub do fork · *Quando* o updater (pós-v1) verifica · *Então* o
  pacote é validado por SHA-256 + Ed25519 com a chave do fork (nunca a chave upstream) antes de
  instalar; *no v1*, a tela "Updates" apenas aponta para as releases.

**RF-27 — Cast direct-stream fallback (Should).** When no Chromecast device is discovered, the
player can fall back to direct streaming instead of blocking the cast action.
- *Dado* nenhum dispositivo Cast descoberto · *Quando* o usuário tenta enviar ao Chromecast ·
  *Então* o app informa e pode continuar a reprodução local direta (sem dispositivo).

## 5. Non-functional requirements

| ID | Requirement | Measurable value |
|---|---|---|
| RNF-01 | Cold start | Launcher → first focusable frame ≤ **3 s** on the reference mid-range setup (AVD Android TV API 34 1080p + one physical device), measured from launch intent |
| RNF-02 | Focus latency | D-pad focus change renders within **≤16 ms** (one 60 Hz frame); no dropped key during normal navigation |
| RNF-03 | Playback performance | **1080p** video with hardware decode when the device supports the codec; AV1 default when available; CPU fallback always announced |
| RNF-04 | 10-foot readability | Minimum UI type ≈ **24 px equivalent** at 1920×1080; overscan-safe margin ≥ **5%** per edge |
| RNF-05 | Target size | Every interactive target ≥ **56×56 px** (transparent hit areas allowed) |
| RNF-06 | Contrast (WCAG AA+) | Text ≥ **4.5:1**, UI components ≥ **3:1** vs effective background, per the frozen baseline; registered exceptions (on-accent 2.60:1, text-faint 3.31–3.63:1) stay flagged pending approval — never silently changed |
| RNF-07 | Platform | min API **24**, target API **34**, ARM, leanback launcher + media keys declared |
| RNF-08 | Theme | **1** theme (dark); zero light-mode assets or code paths on the TV branch |
| RNF-09 | Localization | All **14** upstream languages selectable; QA gate: no overflow/truncation at 10-foot scale on frames 02–23 in any language |
| RNF-10 | Privacy & security | **0** telemetry/analytics calls; network egress only to user-initiated third parties; **0** secrets (OMDb key, Ed25519 key, signing key) in repo or docs |
| RNF-11 | Robustness | Unsupported codec / failed stream / missing file never crash; error state with recovery renders; **0** ANR/crash in QA sessions |
| RNF-12 | Audio continuity | Music keeps playing when leaving the Music screen (MediaSession); remote media keys work system-wide |

## 6. Business rules

| ID | Rule |
|---|---|
| RN-01 | GPL-3.0 is preserved: LICENSE and notices stay, changes are marked, attribution to LucsLabs Studios is visible (README + About card). |
| RN-02 | Brand: the prism is never recolored; "LucsLabs Studios" always beside it; the fork icon lives only in top bars and identity slots — never over players (frames 16–18, 21). |
| RN-03 | "VLC" is a VideoLAN trademark; the app and materials state the project is independent and not affiliated with VideoLAN. |
| RN-04 | The dark baseline (`design/baseline/dark/`) is **view-only**: any design change needs explicit per-item user approval and a log entry in the baseline README. |
| RN-05 | Update key policy: the fork ships its **own** Ed25519 key; the upstream key is never reused; the private key never enters the repo. |
| RN-06 | Destructive actions require double confirmation (clear history, clear all, remove). |
| RN-07 | v1 distribution is sideloading APK only; no store submission in v1. |
| RN-08 | Codec availability is device-driven (`MediaCodecList`); unavailable options render faint/disabled, never silently. |

## 7. Personal data (LGPD)

| Data | Purpose | Where it lives | Leaves the device? |
|---|---|---|---|
| Local media paths/filenames, thumbnails | Library indexing & display | App-private storage | No |
| Watch history + resume positions (`history.db`, SQLite) | History page, resume, "continue watching" | App-private storage | No |
| Stream URL history | Recent streams list | App-private storage | No |
| Settings/preferences (buffering, subtitles, language, accent…) | App behavior | App-private storage | No |
| Subtitle search queries | OpenSubtitles search | Transient | **Only** on explicit user search action |
| Metadata/cover queries | Online covers & metadata | Transient | **Only** when the user enables/triggers the fetch (OMDb) |
| Resolved site streams | yt-dlp streams | Transient | **Only** when the user plays a site stream |
| LAN discovery | Chromecast/DIAL device list | Transient | LAN only, never internet |

- **No telemetry, no analytics, no crash reporting** (decision, interview round 2).
- User controls: clear history (double confirmation, RF-11), clear cache (Sistema tab, RF-24),
  remove monitored folders (RF-24).
- Service credentials (OMDb API key, fork Ed25519 key, APK signing key) are not personal data and
  are managed per RNF-10/RN-05 — never committed.

## 8. Assumptions & constraints

- **A1.** Base codebase: Refrata v2.2.1 (GPL-3.0, © LucsLabs Studios); strategy option A
  (PySide6-android) per `docs/android-tv.md`.
- **A2.** *(revised 2026-12-15, user decision)* `main` is the working branch and holds **only** the
  Android TV version: `android-tv-app` was fast-forwarded into `main` and `tv-android`/
  `android-tv-app` were deleted (local + remote). Removing the remaining desktop-only content
  (modules/QML/keys) is tracked as the S0.1/S1 cleanup slice — `docs/04-backend.md` §5.4.
  Original text: working branch `android-tv-app` (TV-only subset); `main`/`tv-android` keep the
  full tree untouched.
- **A3.** Visual ground truth: 22 locked dark frames + `design/baseline/dark/` captures (census
  v13); dark-only; changes follow RN-04.
- **A4.** No fixed release date; each phase has a "done when" gate (`docs/android-tv.md`).
- **A5.** QA devices: Android TV emulator (AVD 1080p) + one physical TV/box (interview round 3).
- **A6.** Known risk: PySide6 Android wheels are not officially published — phase 0.1 must resolve
  the toolchain (Qt for Android build or python-for-android recipe) before phase 1.
- **A7.** Out of TV scope by decision: AI subtitles (Whisper), PiP/Explorer/desktop integrations.
- **A8.** Upstream desktop docs (`development.md`, `code-signing.md`, `microsoft-store.md`) remain
  reference material for the fork but desktop packaging is not part of the TV branch deliverables.

## 9. Open questions

None of these blocks a Must item:

- **OQ-01.** Which physical device is the QA reference (model affects RNF-01/03 measurement setup,
  not requirement content).
- **OQ-02.** OMDb API key provisioning/quota — needed before the library metadata feature; secret
  handling is a step 7/8 (security/devops) concern.
- **OQ-03.** Chromecast direct-stream fallback (RF-27, Should) in v1 or post-v1 — default: in v1 if
  phase 2 has slack.

## 10. Approval

- [x] Approved by the user (date: 2026-12-14).
- Exit criteria check: every RF has ID + priority + ≥1 acceptance criterion ✔; every RNF is
  measurable ✔; no open question affects a Must item ✔; user approval ✔ (2026-12-14).