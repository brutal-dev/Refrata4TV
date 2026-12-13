# Baseline congelado — Tema Escuro (Refrata4TV)

**Data do congelamento:** 2026-12-12 · **File Figma:** `wh52BNYV7Z7gChOkzSweRf` · **Página:** `03 · Telas` (1:28)

## Política

O tema escuro é **baseline view-only**: as 19 telas (02–20) e a frame de documentação `01 · Tokens` estão
**locked** no Figma. Alterações de design passam a ocorrer **somente no tema Claro**. Qualquer necessidade
de mudar o dark exige desbloqueio supervisionado e registro neste arquivo.

## Estado capturado

- `*.png` — screenshot 1920×1080 (render 1024×576) de cada tela dark no momento do congelamento.
- `census.json` — censo estrutural por tela: id do frame, flag `locked`, root fill e histograma de
  hex@opacidade de todos os fills/strokes sólidos (validação de paleta e regressões futuras).

## Revert aplicado antes do congelamento (herança indevida do Claro)

1. **12 · Ajustes · Legendas (dark):** row "Cor do texto" reconstruída por papel —
   `[F5F5F7, FF7A2F, A3A3AD, 8A8A94, 0C0D10]` (removido `#C2410C` herdado do Claro + shift de papéis).
   Decisão do usuário: no dark, `#0C0D10` substitui o branco como ink padrão do papel (espelho da
   opção branca do row Claro); on-accent também é `#0C0D10`.
2. **12 · Ajustes · Legendas (Claro):** slot 4 `#6E6F78` (off-token) → `#66676F`.
3. **16/17 · Player (Claro):** chip HDR10+ texto `#08150D`/artefato → `#16171A`; metadata sobre mídia
   mantida em `#A3A3AD` (superfícies de mídia permanecem escuras).
4. **01 · Tokens (dark):** on-accent `#FFFFFF` → `#0C0D10` (7.49:1), faint `#6A6A74` → `#8A8A94`,
   nota unificada (removido `#82828C` órfão).

## Paleta dark canônica (theme.py / auditada)

bg `#0C0D10` · surface `#17181D` · surface-2 `#1F2026` · surface-3 `#2A2B32` ·
text `#F5F5F7` / `#A3A3AD` / `#8A8A94` · accent `#FF7A2F` · on-accent `#0C0D10` ·
error fill `#E5484D` / error text `#F2555A` · video-area `#101114` · glass `#181A20`/`#1A1B21`.

Exceções registradas: ícone de marca (Brasa, persistência entre modos); overlays sobre mídia escura;
traços de glifo zero-dim com stroke.

## Log de atualizações do baseline

- **2026-12-12** — congelamento inicial (locks + capturas + census v1) após revert da herança do Claro.
- **2026-12-13** — census v2 + re-captura de 7 telas (02, 03, 04, 07, 10, 12, 20) após fix on-accent ink:
  ícones de play e knob de toggle em containers Brasa sólidos migraram de branco/`#F5F5F7` para `#0C0D10`.
- **Pendente** — ícone verde do chip HDR10+ (nó original apagado do arquivo; aguardando screenshot antigo
  do usuário para reconstruir a forma).
