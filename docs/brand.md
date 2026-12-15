# Refrata · visual identity (LucsLabs Studios)

## Concept

**LucsLabs** = *lux* (light) + *labs* (laboratory). The symbol is a **glass prism in the shape of a
play**: a white ray of light enters from the left and leaves decomposed into a warm spectrum. It is
the product idea in a single image: the VLC engine (the light) passing through LucsLabs' laboratory
and leaving as a new experience.

| Part | File | Use |
|---|---|---|
| Master icon | `src/refrata/resources/brand/icon-1024.png` | stores, site, materials |
| Windows icon | `src/refrata/resources/icon.ico` (16–256 px) | exe, installer, shortcuts, taskbar |
| App icon | `src/refrata/resources/icon.png`, `src/refrata/resources/brand/icon-256.png`, `icon-96.png` | window, side bar logo, About card |
| Block-less symbol | `src/refrata/resources/brand/symbol.png` | over dark backgrounds, splash, videos |
| Key visual | `docs/images/hero.jpg` (1536×1024), `src/refrata/resources/brand/about.jpg` (band) | About card, README, posts |
| Installer | `packaging/windows/installer/art/*.bmp` | Inno Setup side and header |

Down to 32 px the icon uses a simplified vector version (thick outline and solid beam), drawn in
`tools/brand/build_assets.py`. The glass details do not survive those sizes.

## Colors

| Token | Hex | Role |
|---|---|---|
| Graphite | `#0B0A09` / `#1B1B1F` | icon block background and dark theme |
| Brasa (accent) | `#FF7A2F` | default accent color of the app, buttons, progress |
| Amber | `#FFB36B` | spectrum start, "LUCSLABS STUDIOS" eyebrow |
| Magenta | `#E0398C` | spectrum end, occasional use |
| Light | `#FFFFFF` | entering ray, text over the key visual |
| Paper | `#F3EEE7` | warm brand paper for materials (no product light theme; removed 2026-12-14) |

## Typography

Segoe UI Variable Display for titles (Light weight at large sizes, "big text" style), Segoe UI
Variable Text for body. The highlight word comes in Brasa, as in the pt-BR tagline "Todo o motor do
VLC, **refratado** numa experiência nova."

## Rules

- The prism always points right (it is a play).
- Do not recolor the symbol: the spectrum is the brand. For single-color uses, use the white
  outline.
- Next to the symbol, always "LucsLabs Studios" (as such), never "Lux Labs".
- "VLC" is a VideoLAN trademark: in public materials, make clear that Refrata is independent.

## Refrata4TV — fork icon (decided 2026-12-12, repo master 2026-12-14)

The fork gets its own composition that keeps the brand prism and puts it inside a TV:

| Layer | Detail |
|---|---|
| Minimal LED TV | rounded body (rx 18) with a thin `surface-3` `#2A2B32` bezel (stroke), `bg` `#0C0D10` screen, central foot + rounded base `#2A2B32` |
| Prism (player shape) | rounded triangle pointing right (play), stroke-linejoin round, fill+stroke Brasa `#FF7A2F` |
| Refraction | white entering beam `#F5F5F7` (transparent→85% gradient) from the left; exit beam Brasa→amber (`#FF7A2F` 95% → `#F0B43C` 70% → transparent) |
| Glow | Brasa drop-shadow @50% behind the prism (radius per variant) |

- **Vector master:** `src/refrata/resources/brand/refrata4tv-symbol.svg` — exact vector export of
  the prototype mark (6 paths + glow filter + 2 linear gradients). Variants 256/96/48 are rasterized
  from it; the Figma frame "Logo · Refrata4TV" left the canvas in the 2026-12-13 restore, so the repo
  master is the canonical source until the frame is rebuilt.
- **Application in the product:** top bars (48×48 brand tile) and identity slots (About card
  96×96). Page headers stay clean (no icon next to the title).
- **Rules:** never recolor the prism; Brasa/spectrum persist as the single brand accent (the icon has
  no theme variants); next to the symbol, always "LucsLabs Studios"; the VideoLAN independence
  credit stays visible in materials.
- Full composition and decision are recorded in `docs/fork-project-spec.md` §7.

## Regenerate

```powershell
node tools/brand/generate.mjs --plan tools/brand/plan.json --out-dir build/brand/raw   # concepts (gpt-image)
node tools/brand/generate.mjs --plan tools/brand/plan2.json --out-dir build/brand/raw  # symbol + key visual
python tools/brand/build_assets.py --icon c1_prism                                      # all assets
```

API keys come from the Remotion studio's `.env` (`D:\Remotion\Lab\.env`) and are never copied into
this project. Alternative concepts (flask, L monogram, lens) live in `build/brand/raw/`.