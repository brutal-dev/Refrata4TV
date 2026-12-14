# Refrata · identidade visual (LucsLabs Studios)

## Conceito

**LucsLabs** = *lux* (luz) + *labs* (laboratório). O símbolo é um **prisma de vidro em forma de play**:
um raio de luz branca entra pela esquerda e sai decomposto num espectro quente. É a ideia do produto em
uma imagem: o motor do VLC (a luz) passando pelo laboratório da LucsLabs e saindo como uma experiência
nova.

| Peça | Arquivo | Uso |
|---|---|---|
| Ícone mestre | `src/refrata/resources/brand/icon-1024.png` | lojas, site, materiais |
| Ícone do Windows | `src/refrata/resources/icon.ico` (16–256 px) | exe, instalador, atalhos, barra de tarefas |
| Ícone do app | `src/refrata/resources/icon.png`, `src/refrata/resources/brand/icon-256.png`, `icon-96.png` | janela, logo da barra lateral, cartão Sobre |
| Símbolo sem bloco | `src/refrata/resources/brand/symbol.png` | sobre fundos escuros, splash, vídeos |
| Key visual | `docs/images/hero.jpg` (1536×1024), `src/refrata/resources/brand/about.jpg` (faixa) | cartão Sobre, README, posts |
| Instalador | `packaging/windows/installer/art/*.bmp` | lateral e cabeçalho do Inno Setup |

Até 32 px o ícone usa uma versão vetorial simplificada (contorno grosso e feixe sólido), desenhada em
`tools/brand/build_assets.py`. Os detalhes de vidro não sobrevivem a esses tamanhos.

## Cores

| Token | Hex | Papel |
|---|---|---|
| Grafite | `#0B0A09` / `#1B1B1F` | fundo do bloco do ícone e do tema escuro |
| Brasa (destaque) | `#FF7A2F` | cor de destaque padrão do app, botões, progresso |
| Âmbar | `#FFB36B` | início do espectro, eyebrow "LUCSLABS STUDIOS" |
| Magenta | `#E0398C` | fim do espectro, uso pontual |
| Luz | `#FFFFFF` | raio de entrada, texto sobre o key visual |
| Papel | `#F3EEE7` | fundo do tema claro (tons quentes) |

## Tipografia

Segoe UI Variable Display para títulos (peso Light nos grandes, no estilo "big text"), Segoe UI
Variable Text para o corpo. A palavra de destaque vem na cor brasa, como em
"Todo o motor do VLC, **refratado** numa experiência nova."

## Regras

- O prisma sempre aponta para a direita (é um play).
- Não recolorir o símbolo: o espectro é a marca. Para usos de uma cor só, use o contorno branco.
- Ao lado do símbolo, sempre "LucsLabs Studios" (assim mesmo), nunca "Lux Labs".
- "VLC" é marca da VideoLAN: em materiais públicos, deixe claro que o Refrata é independente.

## Refrata4TV — ícone do fork (decidido 2026-12-12, master no repo 2026-12-14)

O fork ganha uma composição própria que mantém o prisma da marca e o coloca dentro de uma TV:

| Camada | Detalhe |
|---|---|
| TV de LED minimalista | corpo rounded (rx 18) com bezel fino `surface-3` `#2A2B32` (stroke), tela `bg` `#0C0D10`, pé central + base arredondada `#2A2B32` |
| Prisma (formato de player) | triângulo arredondado apontando à direita (play), stroke-linejoin round, fill+stroke Brasa `#FF7A2F` |
| Refração | feixe incidente branco `#F5F5F7` (gradiente transparente→85%) entrando à esquerda; feixe de saída Brasa→âmbar (`#FF7A2F` 95% → `#F0B43C` 70% → transparente) |
| Glow | drop-shadow Brasa @50% por trás do prisma (raio por variante) |

- **Master vetorial:** `src/refrata/resources/brand/refrata4tv-symbol.svg` — exportação vetorial exata
  do mark do protótipo (6 paths + filtro de glow + 2 gradientes lineares). Variantes 256/96/48 são
  rasterizadas dele; o frame Figma "Logo · Refrata4TV" saiu do canvas no restore de 2026-12-13, então
  o master do repo é a fonte canônica até o frame ser recriado.
- **Aplicação no produto:** top bars (tile da marca 48×48) e slots de identidade (cartão Sobre 96×96).
  Headers de página permanecem limpos (sem ícone junto ao título).
- **Regras:** nunca recolorir o prisma; Brasa/espectro persistem entre tema escuro e claro (o ícone não
  tem versão clara); ao lado do símbolo, sempre "LucsLabs Studios"; crédito de independência da
  VideoLAN visível nos materiais.
- A composição completa e a decisão estão registradas em `docs/fork-draft-spec.md` §7.

## Regerar

```powershell
node tools/brand/generate.mjs --plan tools/brand/plan.json --out-dir build/brand/raw   # conceitos (gpt-image)
node tools/brand/generate.mjs --plan tools/brand/plan2.json --out-dir build/brand/raw  # símbolo + key visual
python tools/brand/build_assets.py --icon c1_prism                                       # todos os assets
```

As chaves de API vêm do `.env` do estúdio Remotion (`D:\Remotion\Lab\.env`) e nunca são copiadas
para este projeto. Os conceitos alternativos (frasco, monograma L, lente) ficam em `build/brand/raw/`.
