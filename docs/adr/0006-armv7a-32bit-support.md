# ADR-0006 — 32-bit (armeabi-v7a) Android TV support

- **Status:** accepted (2026-12-18) — decision to pursue, gated by a feasibility spike
- **Deciders:** user (fork maintainer)
- **Related:** `docs/03-arquitetura.md` §1.1, §7, §9 (R-1); `docs/01-requisitos.md` §1, RNF-07, A6; ADR-0001

## Context

The fork's QA hardware leg targets a real Android TV box. The user's device (Kinhank G1,
Amlogic S905X4-J) runs a **32-bit-only Android userspace** (`ro.product.cpu.abilist` =
`armeabi-v7a`). The aarch64-only APK (`native-code: arm64-v8a`) is therefore rejected by the
package installer with the ABI-mismatch message ("Esse aplicativo não é compatível com o seu
dispositivo", `INSTALL_FAILED_NO_MATCHING_ABIS` class). The user states 32-bit support is a
hard requirement with no alternative device.

Toolchain facts verified (2026-12-18):
- **Qt 6.8 officially supports Android `armeabi-v7a`** (Qt 6.8 docs: architectures
  `arm64-v8a`, `x86_64`, `x86`, `armeabi-v7a`; Clang 17.0.2 / NDK r26b — the project's pinned
  NDK). Real-world precedent: MerginMaps mobile-sdk builds against `/opt/Qt/6.8.3/android_armv7`.
- **Qt armv7 libraries are obtainable as prebuilts** (aqtinstall `android_armv7` target / Qt SDK
  repository), so Qt itself need not be compiled from source.
- **PySide6/shiboken6 bindings for `armeabi-v7a` do not exist anywhere:** `download.qt.io`
  scanned across all versions (aarch64/x86_64 only, zero armv7/armeabi); PyPI (zero android
  wheels for pyside6/shiboken6); no python-for-android recipe; no community build. Qt for Python
  ships Android bindings only as wheels via their deploy tool.

## Decision

Add **`armeabi-v7a` (32-bit Android TV)** as a supported deployment target alongside the existing
`arm64-v8a` (primary) and `x86_64` (emulator) legs.

Approach: Qt 6.8.3 armv7 prebuilts (aqt `android_armv7`) **+ from-source cross-compile of the
PySide6/shiboken6 bindings for `armeabi-v7a`** (NDK r26b, CPython 3.11 pin) **+ p4a packaging**.

**Gated by a feasibility spike (slice S0.2, first checkpoint):** prove the bindings
cross-compile for `armeabi-v7a` (shiboken6 host-tool + target runtime, and one PySide6 module —
e.g. QtCore) **before** investing in the full pipeline. Explicit **go/no-go with evidence**. If
the spike fails, 32-bit stays unsupported and the target remains 64-bit; the effort stops there.

**Alternatives rejected:** downgrade to a PySide6 version with armv7 wheels (none exist for any
version); native rewrite (abandons the GPL-credited reuse, ADR-0001); requiring a 64-bit device
(user has no alternative — hard requirement).

## Consequences

- **Positive:** reaches 32-bit-userspace Android TV devices (e.g. the Kinhank G1 class), broadening
  the open-source "Android TV in general" target without abandoning the reused stack.
- **Cost / risk:** substantial cross-compilation effort with **no established recipe**; a genuine
  risk of dead ends (Qt never published an open, tested Android-32-bit bindings build). The armv7
  leg introduces a from-source build step the wheel-pinned toolchain (aarch64/x86_64) did not have,
  reducing reproducibility uniformity across legs.
- **Spike-first** keeps the commitment bounded: an early go/no-go prevents an unbounded effort if
  the bindings cannot be cross-compiled.
- Scope/requirements updated: `docs/01-requisitos.md` §1 (platform) and RNF-07; `docs/03-arquitetura.md`
  §1.1 (CPU architecture), §7 (slice S0.2), §9 (R-1).