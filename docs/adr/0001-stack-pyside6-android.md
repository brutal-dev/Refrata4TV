# ADR-0001 — Stack: PySide6-android (option A)

- **Status:** accepted (2026-12-14)
- **Deciders:** user (fork maintainer)
- **Related:** `docs/android-tv.md`, `docs/03-arquitetura.md` §1, `docs/01-requisitos.md` A1/A6

## Context

Refrata4TV is an Android TV port of the desktop Refrata app (GPL-3.0, © LucsLabs Studios). The
existing codebase is PySide6 6.8.1 + QML (`src/refrata/ui/`), a libVLC engine (`engine.py`) and a
semantic theme (`theme.py`). The 22-frame dark design system is already expressed with these
tokens. The port must preserve the GPL-credited codebase and the mapped design system while reaching
Android TV (D-pad, 10-foot, leanback).

## Decision

Keep the existing stack — **option A: PySide6-android** — over the QML/libVLC/theme code, rather than
rewriting natively. Rationale: least rewrite, maximum reuse of the UI, engine, library, history and
i18n, and the design system already mapped from the prototype.

**Alternatives rejected:** native Kotlin + AndroidX Media3/ExoPlayer (best Android integration but a
full rewrite, abandoning reuse); Flutter/React-Native UI over libVLC (new stack, no reuse of the QML
design system). See `docs/03-arquitetura.md` §1.2.

## Consequences

- **Positive:** reuses `src/refrata/` (QML, engine, library, history, i18n, theme); the GPL history
  and credits stay intact; the design system maps 1:1.
- **Cost / risk R-1:** PySide6 Android wheels are not officially published — packaging requires a Qt
  for Android build or a python-for-android recipe (resolved in phase 0.1 / slice S0.1).
- **Cost / risk R-2:** the video render path (vmem → QVideoSink → glass blur) and libVLC hardware
  decode must be re-validated on Android TV; subtitles on the HW path may need the software-decode
  reopen behaviour.
- Desktop-only deps (`jeepney`, `winrt-*`) and desktop-only modules are not carried (see disposition
  in `docs/03-arquitetura.md` §2.1).