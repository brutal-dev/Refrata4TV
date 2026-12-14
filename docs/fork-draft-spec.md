# Refrata4TV — "fork draft": Análise de Telas e Especificação de Adaptação para Android TV

> **QA obrigatório:** gates de verificação (contraste WCAG nó a nó, sanidade geométrica,
> escala visual) vivem em `ui-ux-agent-spec.md` (mesmo diretório do rascunho de trabalho).
> Nenhuma entrega é declarada verificada sem passar por eles.

> **Status (2026-12-14):** protótipo dark completo com **21 frames (02–21)** + `01 · Tokens`,
> locked (view-only); baseline congelado em `design/baseline/dark/` (capturas + census **v7**);
> tema Claro em rebuild (frames saíram do canvas no restore de 2026-12-13); ícone do fork
> replicado nas 19 top bars e master vetorial em `src/refrata/resources/brand/refrata4tv-symbol.svg`;
> features de TV já desenhadas: buffering de rede (frame 21) e caixa de fundo de legendas (cor/tamanho);
> port na branch `tv-android`, Fase 0.1 (toolchain Qt for Android/p4a) pendente. Este documento é a
> fonte canônica da proposta dentro do repo; o rascunho de trabalho externo permanece em
> `refrata-tv-fork-draft-spec.md` fora do repositório.

**Base:** Refrata v2.2.1 (build instalado + repositório upstream, GPL-3.0, © LucsLabs Studios)
**Fontes da análise:** `theme.py`, `settings.py`, `docs/brand.md`, 44 QML + 7 shaders (lidos no build instalado e conferidos contra o repo).

---

## 1. Sistema de design extraído (tokens reais do projeto)

### 1.1 Cores semânticas — tema escuro (padrão do app)

| Token semântico | Valor | Papel |
|---|---|---|
| `bg` | `#0C0D10` | fundo geral (Grafite) |
| `bg-alt` | `#111216` | fundo alternativo |
| `surface` | `#17181D` | cartões, painéis, sidebar |
| `surface-2` | `#1F2026` | hover de cartão, campos, chips |
| `surface-3` | `#2A2B32` | trilhos de slider, elementos internos |
| `text-primary` | `#F5F5F7` | títulos e texto principal |
| `text-secondary` | `#A3A3AD` | legendas, subtítulos |
| `text-faint` | `#6A6A74` | metadados, placeholders, desabilitado |
| `border-subtle` | `#14FFFFFF` (branco 8%) | bordas de cartões |
| `border-strong` | `#26FFFFFF` (branco 15%) | bordas de controles/botões outline |
| `glass` | `#B3181A20` (70%) | painéis de vidro sobre vídeo |
| `glass-strong` | `#E61A1B21` (90%) | vidro intenso |
| `scrim` | `#CC0C0D10` (80%) | sobreposição de saída/modais |
| `shadow` | `#99000000` (60%) | sombras |
| `inverse` / `inverse-text` | `#F5F5F7` / `#111214` | item de navegação selecionado |

### 1.2 Acento e estado

| Token | Valor | Regra do app |
|---|---|---|
| `accent` (Brasa, padrão) | `#FF7A2F` | botões primários, progresso, eyebrow, palavra de destaque |
| `accent-soft` | accent @ 16% | fundos de ícone, linha "em andamento" da fila |
| `on-accent` | `#141414` ou `#FFFFFF` | calculado por luminância (>0.72 → escuro) |
| `status-success` | `#3ECF7A` | ponto verde (ativo) |
| `status-warning` | `#F0B43C` | ponto âmbar (pausado/parcial) |
| `status-idle` | `text-faint` | ponto cinza |

**Outros acentos disponíveis** (configurável): Coral `#FF5A5F`, Azul `#3E91FF`, Índigo `#6C63FF`, Menta `#22C3A6`, Âmbar `#E8A33D`, Rosa `#F25C9A`, Grafite `#8E8E93`.

**Tema claro** (quente): bg `#F1EEE9`, surface `#FBFAF8`, text `#1B1A18`, textDim `#6D6962` — o app é desenhado dark-first; o protótipo TV segue dark como padrão (adequação a sala escura); o claro reconstrói a partir da apólice em `design/baseline/claro/`.

### 1.3 Tipografia

- **Display:** Segoe UI Variable Display (fallback Inter); títulos grandes em peso *Light* com tracking negativo (`-1.6` a `-2`); hero 48–76px; título de página 68px DemiBold.
- **Corpo:** Segoe UI Variable Text (fallback Inter); 13–16px.
- **Eyebrow:** 12px Bold, UPPERCASE, tracking `+2.2`, cor `accent` (ex.: "CONTINUE ASSISTINDO", "OUVINDO AGORA").
- **Números:** `tnum` (tabular) em durações, contadores e relógio.
- **Ícones:** Fluent System Icons (subset embutido, MIT) / Segoe Fluent Icons.

### 1.4 Marca (regras de brand.md)

- Símbolo: **prisma de vidro em forma de play** (luz branca entra à esquerda, sai como espectro quente). Sempre aponta para a direita; nunca recolorir; ao lado, sempre "LucsLabs Studios".
- Brasa `#FF7A2F` é a cor da marca; Âmbar `#FFB36B` e Magenta `#E0398C` pontuais no espectro.
- Assets: `resources/brand/icon-256.png`, `symbol.png`, `splash.png`; key visual `docs/images/hero.jpg`.
- Fork: ícone próprio `refrata4tv-symbol.svg` (TV + prisma + refração), ver §7.

### 1.5 Componentes e geometria

| Componente | Geometria | Estados |
|---|---|---|
| Cartão de mídia (16:9) | raio 18 (grande: 28); gradiente surface2→surface; scrim inferior; badge de duração (preto 55%); barra de progresso (accent) | hover: scale 1.025 + botão play circular branco |
| PillButton | pílula total; h 38–60; variantes `accent` / `filled` (inverse) / `outline` (border-strong) / `glass` / `ghost` (surface2) | hover: lighter 1.08; press: scale 0.96 |
| GlassPanel | raio = min(w,h)/2; blur 48 + saturação 0.25; tint rgba(7%,7%,9%,42%); borda branco 12% | vidro ao vivo sobre vídeo |
| Card de ajuste | raio 32; SettingRow com Toggle/Segmented; ponto de status 8px | — |
| Sidebar (rail flutuante) | pílula 64px; item selecionado = círculo `inverse` com ícone `inverse-text` | hover: branco 6% |
| Fila | linha 72px raio 20; atual = fundo `accent-soft` + título `accent` + EqualizerBars | hover revela ações |
| SeekBar | trilho surface-3, preenchimento accent | — |
| Segmented (opções) | container `surface-2` r20 h40; segmentos texto 16 Inter/Medium gap 20 padding 16; ativo = rect `surface-3` r16 por trás + label branco; indisponível = `text-faint` | referência: 09 · Ajustes |

---

## 2. Inventário de telas (desktop) e decisão de adaptação

| # | Tela desktop (QML) | Conteúdo atual | Decisão para Android TV |
|---|---|---|---|
| 0 | **HomePage** | saudação grande, busca, hero "Continue assistindo" com progresso, 4 cartões de estatística, 3 prateleiras (Reproduzidos recentemente / Adicionados recentemente / Para ouvir) | **Home TV**: hero vira banner de destaque; prateleiras viram linhas horizontais focáveis; estatísticas viram faixa discreta ou saem (progressive disclosure) |
| 1 | **VideosPage** | cabeçalho 68px + busca + "Reproduzir tudo" + Segmentado (ordenação) + grade de cartões | **Vídeos**: grade mantida, com foco D-pad visível; ordenação em menu suspenso (tecla Menu/long-press OK) |
| 2 | **MusicPage/MusicStage** | grade de capas quadradas; modo player = carrossel de capas + dock de vidro | **Músicas**: linha de capas + faixa "Ouvindo agora" com dock de vidro sobre fundo desfocado |
| 3 | **QueuePage** | lista 72px, atual destacada, shuffle/repeat/limpar | **A seguir**: lista vertical com foco; ações por linha no menu de contexto (OK longo / Menu) |
| 4 | **NetworkPage** | campo de URL grande + Colar + Reproduzir; streams recentes | **Streams**: entrada por teclado na tela (D-pad); histórico de URLs como linha |
| 5 | **HistoryPage** | agrupado por dia (Hoje/Ontem/data), busca, limpar com dupla confirmação | **Histórico**: lista por dia mantida; confirmação destrutiva vira diálogo com foco |
| 6 | **SettingsPage** | 8 abas pílula + cartões de SettingRow (8 temas) | **Ajustes**: abas no topo (focáveis); cartões simplificados para o que existe em TV (tema, idioma, playback, som, legendas, biblioteca, sobre) |
| 7 | **PlayerView** | vídeo full-screen + controles de vidro + painéis (trilhas/velocidade/EQ/imagem/sono/capítulos/info) + presets de imagem | **Player TV**: overlay de vidro com controles D-pad; painéis viram páginas focáveis; presets de imagem limitados ao que o SoC suporta |
| 8 | **Sidebar** | rail flutuante vertical (6 itens + abrir + ajustes) | **Substituída por top bar** (padrão Android TV/Google TV) |
| 9 | **QuickPlayer/PiP** | prévia Espaço no Explorer / PiP Windows | **Fora de escopo TV** (sem Explorer; PiP TV é sistema) |

### Padrões que mudam do desktop para a TV

1. **Hover → foco.** Todo estado que hoje depende de `containsMouse` vira estado de foco (anel `accent`, escala/scale 1.03, elevação). Nada de ação disponível só em hover.
2. **Mouse/teclado → D-pad.** ~40 atalhos de teclado colapsam em: setas (navegar), OK (abrir/tocar), Back (voltar/sair do player), Menu (contexto), media keys do controle (play/pause, forward/backward).
3. **10-foot UI.** Tipografia mínima ~24px equivalente (hoje 12–13px); margens overscan-safe (~5% da borda); alvos ≥ 48px.
4. **Janela → tela cheia.** Sem sidebar flutuante; navegação por top bar com indicador de aba ativa (`accent` ou `inverse` como no rail).
5. **Arrastar-e-soltar → intents.** "Solte arquivos aqui" vira "Abrir arquivo" com seletor do sistema (intent `ACTION_VIEW`/`OPEN_DOCUMENT`).

---

## 3. Guia de navegação para o protótipo (Android TV)

### 3.1 Top bar (substitui a Sidebar)

- Posição: topo, altura ~56px de conteúdo + margem segura; fundo `bg` com fade sobre o conteúdo (como Google TV).
- Abas: **Início · Vídeos · Músicas · A seguir · Histórico · Streams · Ajustes** (+ Buscar à direita, com ícone).
- Aba ativa: texto `text-primary` + indicador/underline `accent`; inativa: `text-dim`.
- Logo LucsLabs (prisma) à esquerda, clicável → "Sobre" (créditos LucsLabs Studios + independente da VideoLAN).
- Navegação: D-pad esquerda/direita move entre abas e desce para o conteúdo; Back na primeira aba = sair do app.

### 3.2 Modelo de foco

- **Anel de foco:** contorno 3px `accent` + halo sutil (sombra `shadow`), escala 1.03 no cartão focado (espelha o hover atual).
- **Ordem:** top bar → primeira linha focável → linhas de cima para baixo → dentro da linha, esquerda→direita com "wrap" no fim (volta para a primeira).
- **Foco inicial:** sempre um alvo visível ao entrar na tela (remote morto = app morto).
- **Estados de botão (PillButton TV):** repousa / focado (lighter 1.08 + anel) / pressionado (scale 0.96) / desabilitado (opacity 0.4 — já é a regra do app).

### 3.3 Player

- Controles aparecem com qualquer tecla D-pad e somem após ~4s sem interação (o app já faz `idleHide`; manter).
- Mapa: OK play/pause · seta esq/dir seek ±10s (com overlay de tempo) · seta cima/baixo volume · Back fecha controles/sai · Menu abre painéis (trilhas, legenda, velocidade, áudio, EQ).
- Barra de seek: focável, OK abre o "scrubber" com preview de frames (o desktop já tem storyboard no hover).
- Legendas: busca OpenSubtitles mantida; legendas por IA (Whisper) **fora do MVP TV** (SoC de TV não roda).

### 3.4 Fluxos principais (histórias de navegação)

1. **Ligar TV → Home** → hero "Continuar assistindo" focado por padrão → OK retoma do ponto salvo (o histórico já guarda `pos`).
2. **Procurar arquivo:** Home → aba Vídeos → grade → OK toca (abre player em tela cheia).
3. **Música:** Músicas → capa → OK toca → "Ouvindo agora" com dock de vidro; Back volta à lista com a música tocando (background via MediaSession).
4. **Stream:** Streams → teclado → colar/digitar URL → Reproduzir.
5. **Retomar:** Histórico → entrada do dia → "Stopped at 4:10" → OK retoma.

---

## 4. Frames do protótipo "fork draft"

Canvas: **1920×1080** (Full HD TV), com guia de área segura (margem 5% ≈ 96px horizontal / 54px vertical).

| Frame | Conteúdo |
|---|---|
| 00 · Cobertura | capa do fork draft: símbolo prisma + "Refrata TV — fork draft" + base LucsLabs Studios |
| 01 · Tokens | coleção de variáveis (cores semânticas dark, acentos, status, escala tipográfica, raios) |
| 02 · Home | top bar + banner hero "Continue assistindo" (progresso accent) + linhas: Reproduzidos recentemente, Adicionados recentemente, Para ouvir; cartão de estatística discreto |
| 03 · Home · foco | mesmo frame com cartão focado (anel accent + escala) para documentar o estado de foco |
| 04 · Vídeos | grade 16:9 com foco em um cartão + menu de ordenação |
| 05 · Músicas | linhas de capas quadradas + faixa "Ouvindo agora" |
| 06 · A seguir | lista da fila com item atual destacado (accent-soft + equalizer) |
| 07 · Streams | campo de URL + teclado TV + streams recentes |
| 08 · Histórico | lista agrupada por dia com posição de parada |
| 09 · Ajustes | abas + cartões (Geral, Reprodução, Som, Legendas, Biblioteca, Sistema, Sobre) |
| 10 · Ajustes · Reprodução | card "Playback" (retomar, hw decode, skip intro) + "Controles do player" (seek ±, progresso miniatura, timeout overlays) + row "Streaming de rede" |
| 11 · Ajustes · Som | card "Saída de áudio" (device, normalização, downmix) + "Equalizador" (preset, ganho, realce de diálogo) |
| 12 · Ajustes · Legendas | card "Aparência da legenda" (tamanho, cor via swatches, caixa de fundo, cor da caixa, tamanho da caixa) + "Fonte & busca" (fonte, busca automática, idioma) |
| 13 · Ajustes · Biblioteca | card "Pastas monitoradas" (filmes, séries, scan) + "Metadados & cache" (idioma, capas online, limpar cache) |
| 14 · Ajustes · Sistema | card "Sistema" (canal, logs, telemetria) + "Armazenamento" (cache, espaço livre, backup) |
| 15 · Ajustes · Sobre | identidade do fork (ícone 96 + nome + rows licença/fonte/créditos) + card "Atualizações" (canal, verificar, changelog) |
| 16 · Player · vídeo | overlay de vidro: seek + botões D-pad + badge HDR + título |
| 17 · Player · painéis | painel de trilhas/legendas e de velocidade (foco) |
| 18 · Player · música | carrossel de capas + dock de vidro sobre fundo desfocado |
| 19 · Diálogos | confirmar "Limpar histórico" (dupla confirmação) + menu de contexto de cartão |
| 20 · Vazio/erro | biblioteca vazia, arquivo ausente, stream falhou |
| 21 · Player · buffering | estado de loading sobre o vídeo: scrim glass 0.70, controles ocultos, spinner accent + "Carregando…" |

**Ordem no canvas/layers (decidido 2026-12-12):** a numeração segue a ordem do canvas — `09 · Ajustes` → abas `10–15` (Reprodução…Sobre) → `16–20` (players, diálogos, vazios). A família Ajustes é contígua (09 + 10–15) na coluna esquerda→direita da página 03. `21 · Player · buffering` foi acrescentado em 2026-12-13 após o frame 16.

### Variáveis Figma a criar (mapeamento 1:1 dos tokens)

- Coleção `Refrata TV`: modo **Dark** (e Light opcional)
  - `surface/bg`, `surface/bg-alt`, `surface/1`, `surface/2`, `surface/3`
  - `text/primary`, `text/secondary`, `text/faint`, `text/inverse`
  - `border/subtle`, `border/strong`
  - `glass/soft`, `glass/strong`, `overlay/scrim`
  - `accent/primary` (#FF7A2F), `accent/soft`, `accent/on`
  - `status/success` (#3ECF7A), `status/warning` (#F0B43C), `status/idle`
- Estilos de texto: `display/hero` (Light, tracking −1.6), `display/page` (68 DemiBold −2), `title/card` (15 DemiBold), `body` (13–16), `eyebrow` (12 Bold uppercase +2.2), `meta` (11–12 uppercase +1.6–2.4)
- Raios: `card/16:9` 18, `card/large` 28, `panel` 32, `hero` 36, `pill` 999

---

## 5. Observações de conformidade

- **GPL-3.0:** o fork deve manter a licença e marcar mudanças; o protótipo é derivado do design do Refrata (© LucsLabs Studios) — atribuição obrigatória em materiais públicos.
- **Marca:** não recolorir o prisma; sempre "LucsLabs Studios" ao lado; deixar claro que o projeto é independente da VideoLAN ("VLC" é marca deles).
- **Nome do fork (decidido): "Refrata4TV"** — aplicado no protótipo (cartão Sobre, cobertura, tokens). A GPL não protege marca; verificar registro antes de distribuição pública.
- **Repositório (decidido 2026-12-12):** fork criado via `gh` em **`brutal-dev/Refrata4TV`** (público), push de `main` completo do upstream `LucsLabsStudios/refrata` (histórico preservado). Remotes: `origin` → fork, `upstream` → LucsLabs. Clone de trabalho: `C:\Users\caiqu\AppData\Local\Temp\opencode\Refrata4TV` (sessão movida para lá). Updater Ed25519 exige chave própria do fork antes de qualquer release.
- **Tema Claro (decidido 2026-12-12, rolagem total):** paleta derivada na página 01 (frame "Tokens · Tema Claro", 13 papéis com ratios WCAG auditados: Claro passa AA em tudo, 4.92–17.92:1). **19 frames Claro** na página 03 (rows y2400+): provas `02 · Home · Claro` (90:293) e `09 · Ajustes · Claro` (90:403) + 17 rolagens (03–08, 10–20). Regras de recolor: papéis semânticos mapeados 1:1; prisma da marca mantém Brasa (fill+stroke accent); superfície de vídeo permanece escura (`#101114` fora do MAP) com textos de overlay invertidos quando sem ancestral claro válido (pills claras são siblings baked — labels preservados por lista); scrims com alpha mantidos, captions anotadoras acima do scrim em `text-primary`; pretos opacos removidos fora de players. **Auditoria do escuro (pendente de aprovação):** on-accent branco 2.60:1 ✗ (recomendado texto escuro sobre accent) e text-faint 3.31:1 ✗ (recomendado #82828C). Os frames Claro **saíram do canvas** no restore de 2026-12-13; o rebuild parte da spec + apólice em `design/baseline/claro/`.
- **Auditoria programática (2026-12-12, rodada final):** contraste WCAG nó a nó (fundo efetivo por ancestro sólido) + geometria (overflow/overlap/zero) nos 38 frames. Correções: `text-faint` dark `#82828C`→`#8A8A94` (4.79:1 em surface-2) e claro `#6E6F78`→`#66676F` (5.02:1 em surface-2); `status-error` dark texto `#E5484D`→`#F2555A` (4.85:1 em surface-2; fill mantém `#E5484D` com ink escuro 4.98:1); badges de tempo no Claro → texto branco sobre chip preto@55; HDR10+ (16 dark) texto `#08150d`→`#F5F5F7` sobre chip `#1F2026`; badges 08 realinhados ao rail 70 (overflow +6px). Falsos positivos conhecidos do auditor: textos de overlay do player (siblings baked de `video-area`, o `effBg` por ancestro não vê o fundo real — render correto sobre vídeo escuro). Geometria: OK nos 38 frames (vetores zero-dim com stroke = traços de glifo legítimos).
- **Semântica de cores & miniaturas (decidido 2026-12-12, pós-auditoria do usuário):** novo role `status-error` (dark `#E5484D` texto 4.98:1 / fill com texto escuro 4.98:1; light `#B42318` 6.57:1) aplicado a ações destrutivas (Limpar tudo, Remover do histórico) em ambos os modos. Flags de legibilidade do escuro corrigidas: `on-accent` passa a texto escuro `#0C0D10` sobre Brasa (7.49:1) e `text-faint` escuro sobe a `#82828C` (4.66:1). Badge HDR10+ vira chip feature neutro (`surface-2` + `text-primary`), coerente com "AV1 · Opus". Swatches de Legendas = paleta derivada de tokens (sem cores de status; hex crus documentados como paleta de usuário). Formato de miniatura por tipo de mídia: vídeo **16:9** (poster do hero corrigido de 1.90:1 → 711×400; thumbs 16:9 adicionados em Histórico 06→08), música **quadrada** (capas 05 e fila 06 — 56×56 correto). **Persistência de marca:** o ícone do fork não tem versão clara — beams/stop/base do ícone mantêm valores do dark em todos os frames Claro.
- **Port (decidido 2026-12-12): opção A — PySide6-android.** Mantém o stack existente (PySide6 6.8.1 + QML em `src/refrata/ui/`, engine VLC em `src/refrata/engine.py`, tema em `theme.py`); menor reescrita, reaproveita o design system mapeado no protótipo. Riscos conhecidos: empacotamento Android do PySide6 menos maduro que o desktop (wheels Android não oficiais — caminho via build próprio/p4a ou shell Qt Activity), libVLC Android como backend de mídia, e paridade de D-pad/10-foot a construir sobre o QML atual. Branch de trabalho: `tv-android`.

---

## 7. Identidade do fork — nome e ícone (decidido 2026-12-12)

### 7.1 Nome
- **Refrata4TV** — nome público do fork. Sublinha "Adaptação Android TV" no cartão Sobre.

### 7.2 Ícone (frame "Logo · Refrata4TV", página 02 · Componentes — variantes 256 / 96 / 48)
Composição em SVG vetorial (camadas, do fundo para a frente):
1. **TV de LED minimalista:** corpo rounded (rx 18) com bezel fino `surface-3` (#2A2B32, stroke 6), tela `bg` (#0C0D10), pé central + base arredondada `surface-3`.
2. **Prisma Refrata (v2 — formato de player):** triângulo arredondado **apontando à direita** (play-prism, stroke-linejoin round, stroke 10 + fill) em `accent` Brasa (#FF7A2F) — segue o formato do símbolo original (play), não o de pirâmide.
3. **Luz refratada (segue o símbolo principal):** feixe incidente branco (#F5F5F7, gradiente transparente→85%) entrando pela esquerda do prisma + feixe refratado na saída com gradiente Brasa → âmbar (#FF7A2F 95% → #F0B43C 70% → transparente), como a refração do ícone original.
4. **Efeito:** glow Brasa (drop-shadow 0/0, raio 28/10/6 por variante, accent @50-55%) por trás do prisma — ecoa o halo do app principal.

### 7.3 aplicação no protótipo
- **Top bars:** tile da marca com o ícone do fork 48×48 (glow raio 6). Desde 2026-12-13 o mark está replicado nas **19 telas** (clone dos 6 vectors de `02 · Home` nas 18 que não o tinham).
- **Headers de tela:** o ícone do fork vive **apenas nas top bars** (e nos slots de app-identity como o cartão Sobre). Headers de página (eyebrow + título + sub) permanecem limpos — sem ícone junto ao título — mantendo consistência com as demais telas (decisão 2026-12-12).
- **Cartão Sobre:** o slot do símbolo principal (96×96) passa a exibir o ícone do fork; a atribuição permanece pelas linhas de texto ("Baseado em Refrata v2.2.1", "GPL-3.0 · © LucsLabs Studios", ""VLC" é marca da VideoLAN").
- **Nota de runtime (Figma MCP):** `createNodeFromSvg` dimensiona o wrapper frame de forma não determinística; o build canônico do ícone usa SVG com coordenadas naturais 256 + `viewBox="0 0 256 256"` + `width/height` alvo, reparentando os 5 vetores ao destino (padrão verificado: frame e filhos na escala correta).
- **Cartão Sobre:** mantém o símbolo principal (attribution © LucsLabs Studios) acima do título "Refrata4TV".
- **Master no repo (2026-12-14):** `src/refrata/resources/brand/refrata4tv-symbol.svg` — exportação vetorial exata do mark (6 paths + glow filter + 2 gradientes). O frame Figma do ícone saiu do canvas no restore; o master do repo é a fonte canônica até o frame ser recriado.

---

## 6. Prioridades do fork — AV1 & Chromecast (decidido 2026-12-12)

O fork é focado em **decodificação AV1** e **Chromecast**; essas prioridades são tratadas como primeiro-cidade no produto e no protótipo:

### 6.1 Decodificação AV1
- **Codec padrão = AV1** no controle novo de Ajustes (card "Decodificação & Chromecast", tela 09): segmented `Auto | AV1 | HEVC | H.264` com AV1 selecionado por padrão; fallback HEVC/H.264 como opção.
- **Player de vídeo (tela 16):** chip de codec em uso na linha de meta — `[ícone chip] AV1 · Opus` (surface-2, r18, ícone `text-secondary`, label `text-primary`), ao lado da tag HDR10+ (`status-success`). O chip reporta o codec de vídeo+áudio ativos, não o codec do container.
- Backend (quando portado): hwdecode AV1 via `avcodec-hw any` com preferência explícita a `av1` no seletor de prioridade; status "ativo — avcodec-hw any" já documentado na tela 09.
- Segmented de codecs (card "Decodificação & Chromecast"): conjunto completo da plataforma Android TV — `Auto | AV1 | VP9 | HEVC | H.264 | MPEG-2 | VC-1` — com três estados: selecionado (chip `surface-3` + label branco), disponível (`text-primary`) e **indisponível (`text-faint`)** conforme o `MediaCodec` do dispositivo. Referência de protótipo: Google TV 2023+ (hw AV1) → MPEG-2/VC-1 sem decoder no device. Legenda fs16 `text-secondary`: "Cinza = indisponível neste dispositivo." No runtime, a lista é populada via `MediaCodecList` (video decoders) com estilo desabilitado para codecs ausentes.

### 6.2 Chromecast
- **Player de vídeo:** botão Chromecast dedicado na linha de ações (círculo glass-strong 56, ícone cast 24 `text-primary`), à esquerda dos ícones utilitários; fila/queue segue como secundário.
- **Ajustes:** select de dispositivo "Living Room ▾" no card "Decodificação & Chromecast" (pill surface-2 h40 r20, grupo label+chevron centrado), descoberta via DIAL/Cast.
- Roadmap técnico: suporte a Cast sender (DIAL + receiver app) e fallback de streaming direto quando sem device.

### 6.3 Transporte do player de vídeo (ergonomia 10-foot)
- Cluster central `[−10s 72 | play 96 | +10s 72]`, gap 32, raio completo (r36/r48) — hierarquia play:lados ≈ 1.33 (mesma linguagem do `MusicStage` do player de música, em escala de palco).
- Botões da linha de ações: grupos `[ícone 24 + 8 + label]` centrados no frame; alvos ≥ 56px.

## Baseline congelado do tema escuro (2026-12-12)

O tema escuro passa a ser **view-only**: as 19 telas (02–20) e a frame `01 · Tokens` estão locked no
Figma e capturadas em `design/baseline/dark/` no repo (PNGs + census.json com hex@opacidade por tela).
Alterações de design ocorrem somente no tema Claro; mudanças no dark exigem desbloqueio supervisionado
e registro no README do baseline.

Revert pre-congelamento (herança indevida do Claro no dark):
1. 12 · Legendas (dark): row `Cor do texto` = [F5F5F7, FF7A2F, A3A3AD, 8A8A94, 0C0D10] (removeu #C2410C herdado; ink = 0C0D10 por decisão do usuário).
2. 12 · Legendas (Claro): slot 4 #6E6F78 off-token → #66676F.
3. 16/17 Player (Claro): chip HDR10+ → #16171A; metadata sobre mídia permanece #A3A3AD.
4. 01 · Tokens (dark): on-accent #0C0D10 (7.49:1), faint #8A8A94, nota unificada (removeu #82828C).

## Restore do usuário ao estado pré-fixes (2026-12-13)

Usuário restaurou o arquivo Figma (client-side) para a versão `2432184978923915303`. Estado resultante:
19 telas dark + 19 Claro presentes, canvas na disposição antiga, sem locks. Política reafirmada:
**tema Escuro = view-only** até aprovação explícita de mudança específica; locks re-aplicados (19 telas +
`01 · Tokens`). Baseline re-capturado (PNGs + census v3 em `design/baseline/dark/`). Valores
pré-audit ficam congelados as-found (on-accent branco 2.60:1, faint `#6A6A74`, row Legendas com status
colors, HDR verde `#3ECF7A` + texto `#08150D` na 16, scrims 760 no hero 02/03) — flags registrados
como pendentes de aprovação, não corrigidos. Os frames Claro e o frame do ícone saíram do canvas neste
restore; o rebuild do Claro parte da apólice em `design/baseline/claro/` e o master do ícone vive no repo.

## Baseline v4–v7 e fixes (2026-12-13)

- **(c)** Ícone de marca replicado nas 18 telas dark que não o tinham (clone dos 6 vectors de
  `02 · Home` em (85,32)–(123,58)); census v4; zoom 4× verificado em 04/12/16.
- **(d)** Feature buffering de rede (ver seção abaixo): row em 10 + frame `21 · Player · buffering`
  (id 132:198); census v5.
- **(e)** Bugfix da feature: mark oculto em 21 (6 vectors `visible=false`; o census conta todos os nós,
  o PNG é o ground truth); os 4 pills colapsados de 10 substituídos pelo segmented padrão de 09
  (container `1f2026` r20 + destaque `2a2b32` + label ativo branco); census v6.
- **(f)** Destaque do segmented de 10 com `cornerRadius=16` (igual ao highlight de 09; geometria não
  altera o census).
- **(g)** Feature legendas (ver seção abaixo): census v7.

## Feature: buffering de rede (2026-12-13)

Aprovação explícita do usuário sobre a view-only do dark. Escopo:
1. `10 · Ajustes · Reprodução`: row `Streaming de rede` (card 430→520) com segmented pills
   `Auto` (default, accent + on-accent ink 0C0D10) / `Leve` (300ms) / `Padrão` (1000ms) /
   `Pesado` (3000ms); helper text text-secondary.
2. `21 · Player · buffering` (id 132:198): clone do 16 com camada de controles oculta (cluster central
   + placas irmãs, linha inferior de pills, cluster top-right), scrim glass 181A20@0.70, spinner arc
   accent 56×56 + label `Carregando…` text-primary. Back, meta, timeline, badges e marca preservados
   (a marca passa a ser oculta neste estado — ver (e)).
3. `16 · Player · vídeo`: revertido ao estado aprovado (playing com controles).
Mapeamento técnico (port): presets → `:network-caching=300|1000|3000` em media option do libVLC;
`Auto` = default do VLC (omitido); persistência QSettings `streaming/network-caching`; efeito em
novas aberturas de mídia. v2: cache adaptativo (subida em stall) e hint de stream na tela Streams.

## Feature: legendas — cor e tamanho da caixa de fundo (2026-12-13)

Aprovação explícita do usuário sobre a view-only do dark. Em `12 · Ajustes · Legendas`
(card "Aparência da legenda" 430→610, 5 rows pitch 90px), duas rows novas após "Caixa de fundo":
1. `Cor da caixa` — 4 swatches ELLIPSE 40×40 (Preto #000000, Branco #FFFFFF, Carbono #17181D,
   Grafite #2A2B32), right-rail 1080. Carbono = fill do card; anel text-faint #6A6A74 2px em todos
   os swatches (color-chip) para legibilidade.
2. `Tamanho da caixa` — slider percentual (track #2A2B32 r3, fill #FF7A2F, knob #FFFFFF 24×24,
   label "100%"), geometria do slider "Tamanho" do texto.
Técnico (port): cor/padding via renderizador de legendas (ASS/SSA ou overlay Qt); QSettings
`subtitles/background-color` e `subtitles/background-size`. Paridade no rebuild do Claro.

## Documentação do fork (2026-12-14)

- `README.md` e `README.pt-BR.md` reescritos para o fork: proposta, ícone novo, tudo o que o projeto
  oferece (UI 10-foot, telas 02–21, AV1/Chromecast, buffering, caixa de legendas, temas, updater com
  chave própria), galeria do protótipo e roadmap de fases.
- Esta proposta trazida para o repo como `docs/fork-draft-spec.md` (fonte canônica no projeto).
- `docs/brand.md` ganha a seção do ícone Refrata4TV; master vetorial em
  `src/refrata/resources/brand/refrata4tv-symbol.svg` (exportado do protótipo em 2026-12-14).
- `docs/android-tv.md` com mojibake corrigido e row de mapeamento do frame 21.
- Estado do protótipo: 21 frames dark locked + `01 · Tokens`; baseline v7; Claro em rebuild;
  Fase 0.1 (toolchain) pendente na branch `tv-android`.