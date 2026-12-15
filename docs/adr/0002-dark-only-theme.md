# ADR-0002 — Dark-only theme (drop light + theme switch)

- **Status:** accepted (2026-12-14)
- **Deciders:** user (fork maintainer)
- **Related:** `docs/01-requisitos.md` RF-02, RNF-08, RN-04; `docs/fork-project-spec.md` (Light theme
  removed); `design/baseline/dark/README.md`; `src/refrata/theme.py`

## Context

The light theme was removed from the project on 2026-12-14 by user decision (Figma page `04 · Claro`
deleted, `design/baseline/claro/` deleted, docs rewritten dark-only). The product is dark-first
(dark-room suitability); no light mode is planned. The theme switcher ("Tema" row) was also removed
from Ajustes › Geral (decision (l)).

However, the **current `src/refrata/theme.py` still contains** a `light` palette and a `theme`
setting (`dark | light`) with a switch path, carried over from upstream desktop.

## Decision

The TV branch ships **dark only**. Concretely, for slice S1:
- Remove the `light` palette from `theme.py` (keep only the frozen `dark` tokens).
- Remove the theme switch from the UI (no "Tema" row); `theme` is not a user-selectable setting on
  TV. Accent selection (Brasa default) follows the design (frame 09) and is independent of this.
- The dark baseline (`design/baseline/dark/`) stays **view-only** (RN-04): any palette/layout change
  needs explicit per-item user approval and a baseline log entry.

## Consequences

- **Positive:** satisfies RF-02, RNF-08 (zero light-mode assets/code paths on the TV branch); a
  single frozen token set simplifies contrast auditing (RNF-06).
- **Note:** frozen contrast flags (on-accent 2.60:1, text-faint 3.31–3.63:1, off-token HDR) remain
  **pending approval** — they are not silently changed (RN-04).
- **Action:** `theme.py` light palette + switch removal is an implementation task in S1; until then
  the code still carries light (upstream inheritance).