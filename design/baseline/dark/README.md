# Baseline congelado — Tema Escuro (Refrata4TV)

**Congelamento:** 2026-12-12 · **Restore do usuário:** 2026-12-13 (Figma version `2432184978923915303`) ·
**File Figma:** `wh52BNYV7Z7gChOkzSweRf` · **Página:** `03 · Telas` (1:28)

## Política (vigente desde 2026-12-13)

O tema escuro é **view-only**: as 19 telas (02–20) e a frame `01 · Tokens` estão **locked** no Figma.
Nenhuma alteração no dark sem aprovação explícita do usuário para um item específico. Alterações de
design correm pelo tema Claro. Dano/regressão em tela dark: reportar e pedir desbloqueio supervisionado.

## Estado capturado (baseline restaurado, "as-found")

- `*.png` — screenshot 1920×1080 (render 1024×576) de cada tela dark após o restore.
- `census.json` — id, `locked`, root fill e histograma hex@opacidade de fills/strokes sólidos por tela.

O restore do usuário retornou o dark ao estado **pré-fixes de auditoria**. Valores congelados como estão:

- on-accent: branco `#FFFFFF` sobre Brasa (**2.60:1 — flag WCAG AA pendente de aprovação**; alternativa
  auditada `#0C0D10` = 7.49:1, não reaplicada sem aprovação explícita).
- text-faint: `#6A6A74` (valor pré-auditoria; a auditada era `#8A8A94`).
- 12 · Legendas: row "Cor do texto" original com `#3ECF7A` e `#F0B43C` (status colors).
- 16 · Player · vídeo: ícone HDR10+ verde `#3ECF7A` + texto HDR off-token `#08150D` (as-found).
- 02/03 · Home: scrims de 760px no hero (residuais de layout anterior, as-found).

Esses itens **não são bugs a corrigir agora** — são o baseline escolhido pelo usuário. Flags de
contraste/higiene ficam registrados como pendentes de aprovação explícita.

## Paleta dark (congelada as-found)

bg `#0C0D10` · surface `#17181D` · surface-2 `#1F2026` · surface-3 `#2A2B32` ·
text `#F5F5F7` / `#A3A3AD` / `#6A6A74` · accent `#FF7A2F` · on-accent `#FFFFFF` (flag) ·
status-success `#3ECF7A` · status-warning `#F0B43C` · video-area `#101114` · glass `#181A20`/`#1A1B21` ·
accents configuráveis `#FF5A5F #3E91FF #6C63FF #22C3A6 #E8A33D #F25C9A #8E8E93`.

Exceções registradas: ícone de marca (Brasa, persistência entre modos); overlays sobre mídia escura;
traços de glifo zero-dim com stroke.

## Log de atualizações do baseline

- **2026-12-12** — congelamento inicial (locks + capturas + census v1) após revert da herança do Claro.
- **2026-12-13 (a)** — census v2 + re-captura de 7 telas após fix on-accent ink (ícones/knob em Brasa).
- **2026-12-13 (b)** — restore client-side pelo usuário para `2432184978923915303`; locks re-aplicados
  (19 telas + `01 · Tokens`); capturas + census v3 re-feitos; política view-only reafirmada.
- **Apólice** — capturas do Claro (19 telas + tokens) em `../claro/` (commit 4482a83). Os frames Claro
  **saíram do canvas** após o restore (página 1:28 tem apenas as 19 dark); o rebuild do Claro sairá da
  spec + apólice PNGs, em fase supervisionada própria.
- **2026-12-13 (c)** — ícone de marca replicado nas 18 telas dark que não o tinham (aprovação explícita
  do usuário; clone dos 6 vectors de `02 · Home` em (85,32)-(123,58)); capturas + census v4 re-feitos;
  census 19/19 `HAS`. Verificação visual zoom 4× em 04/12/16 ok.
- **2026-12-13 (d)** — feature **buffering de rede** (aprovação explícita do usuário sobre a view-only):
  row "Streaming de rede" com segmented pills Auto/Leve/Padrão/Pesado em 10 · Reprodução (card 430→520);
  novo frame **21 · Player · buffering** (id 132:198, clone do 16 com camada de controles oculta + scrim
  glass 0.70 + spinner arc accent + "Carregando…"); 16 revertido ao estado aprovado (playing). Capturas
  20 telas + census v5. UI nova usa on-accent auditado `#0C0D10` (7.49:1), não o branco congelado.
- **2026-12-13 (e)** — bugfix da feature buffering (reportado pelo usuário):
  - **21 · Player · buffering:** o mark de marca (6 vectors) ficava visível através do scrim 0.70 —
    agora `visible=false` nos 6 vectors (estado de loading não exibe a marca). Os vectors continuam na
    árvore e o census os conta (metodologia "conta todos os nós"); o PNG é o ground truth visual.
  - **10 · Ajustes · Reprodução:** os 4 pills de largura fixa colapsavam o texto nas bordas (auto-layout
    reduziu 92/84/96/88 → hug 36/36/54/57). Substituídos pelo **padrão segmented de `09 · Ajustes`**
    (Decodificação & Chromecast): container único `1f2026` r20 h40 + textos Inter/Medium 16 (gap 20,
    padding 16) + destaque do ativo `2a2b32` (surface-3) por trás + texto `ffffff`; inativos `f5f5f7`.
    Auto ativo. Sem hex novo; contrastes: ffffff/2a2b32 = 14.1:1, f5f5f7/1f2026 = 14.9:1 (AA+).
  - Capturas re-feitas de 10 e 21; census v6 (só 10 mudou; 21 igual por conta de nó oculto).
- **2026-12-13 (f)** — refinamento do segmented de 10 (reportado pelo usuário): o destaque do ativo
  (`segment-highlight`, 57×32 `2a2b32`) estava com `cornerRadius=0` (quadrado) dentro do container
  arredondado. Corrigido para **`cornerRadius=16`**, igual ao highlight de referência de `09 · Ajustes`
  (rect 49×32 r16). `cornerRadius` é geometria (não fill) → census hex de 10 inalterado; PNG re-capturado.
- **2026-12-13 (g)** — feature **legendas** (aprovação explícita do usuário sobre a view-only): em
  `12 · Ajustes · Legendas`, card "Aparência da legenda" 430→610 (5 rows, pitch 90px) com duas rows novas
  após "Caixa de fundo":
  - **"Cor da caixa"** — 4 swatches `ELLIPSE 40×40` (Preto `#000000`, Branco `#FFFFFF`, Carbono `#17181D`,
    Grafite `#2A2B32`), right-rail 1080. Carbono = fill do card → invisível sem borda; aplicado **anel
    `text-faint #6A6A74` 2px** em todos os swatches (color-chip padrão) para legibilidade sobre o card.
  - **"Tamanho da caixa"** — slider percentual (track `2a2b32` r3, fill `ff7a2f`, knob `ffffff` 24×24,
    label `100%`), geometria idêntica ao slider "Tamanho" do texto.
  - Sem token novo fora de `#000000`/`#FFFFFF` (canônicos, cores de renderização da legenda). Captura 12
    re-feita; census v7. Paridade no rebuild do Claro.
