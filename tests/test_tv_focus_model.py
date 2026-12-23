"""Regression locks for the TV focus model (W-FIX-1/2, 2026-12-22/23 G1 investigation).

Source-level invariants that on-device verification proved load-bearing:

1. Focus rings must read ``parent.activeFocus``. The ring Rectangle is a child of
   the focusable control; an unqualified ``activeFocus`` inside the ring resolves
   to the ring's own property (always false for a non-focusable child), so the
   ring never rendered on any platform. This was the root cause of "no focus
   visibility" on the G1 (verified on-device 2026-12-23: focus lands, ring absent).
2. Every screen declares ``focusFirst()`` so the shell seeds a real leaf instead
   of falling back to the inert screen root (inert root swallows the D-pad).
3. The temporary DIAG(2026-12-22) navigation overlay is fully removed: no markers
   in ``src/refrata`` and no ``_Diag`` in ``tvshell.py``.
"""
from __future__ import annotations

import re
from pathlib import Path

import pytest

TV_DIR = Path(__file__).resolve().parents[1] / "src" / "refrata" / "ui" / "tv"
SRC_DIR = Path(__file__).resolve().parents[1] / "src" / "refrata"

SCREENS = ["Home.qml", "Videos.qml", "Music.qml", "Queue.qml", "History.qml", "Streams.qml"]

BARE_RING = re.compile(r"border\.width:\s*activeFocus\s*\?")
# Qualified reads are fine: `parent.` (the ring's focusable control) or a named id
# (e.g. Streams' URL field reads `inputField.activeFocus`).
QUALIFIED_RING = re.compile(r"border\.width:\s*(?:parent|\w+)\.activeFocus\s*\?")
ANY_RING = re.compile(r"border\.width:.*activeFocus\s*\?")
RING6 = re.compile(r"parent\.activeFocus\s*\?\s*6\s*:\s*0")


def _tv_qml_files():
    return sorted(TV_DIR.glob("*.qml"))


def test_no_bare_activefocus_ring_bindings():
    """A ring binding must never read its own activeFocus (always false)."""
    offenders = []
    for qml in _tv_qml_files():
        for n, line in enumerate(qml.read_text(encoding="utf-8").splitlines(), 1):
            if ANY_RING.search(line) and BARE_RING.search(line):
                offenders.append(f"{qml.name}:{n}: {line.strip()}")
    assert not offenders, "focus ring reads its own activeFocus: " + "; ".join(offenders)


def test_rings_read_a_qualified_activefocus():
    """Every ring-style border binding must read a qualified activeFocus.

    The 2026-12-23 root cause was an unqualified read inside the ring's own
    Rectangle (always false). A named read (``inputField.activeFocus``) or
    ``parent.activeFocus`` is correct; a bare read is the bug class.
    """
    hits = 0
    for qml in _tv_qml_files():
        for line in qml.read_text(encoding="utf-8").splitlines():
            if ANY_RING.search(line):
                hits += 1
                assert QUALIFIED_RING.search(line), f"{qml.name}: {line.strip()}"
    assert hits >= 34, f"only {hits} ring-style bindings found (expected >= 34)"


def test_ring_family_count_locked():
    """Ring-family lock: 34 frozen rings (2026-12-22/23 audit) + 1 search result row
    (W-FIX-4a, 2026-12-23) + 2 Settings rings (tab pill + enabled row, W-FIX-4b,
    2026-12-23). A drop means rings were deleted silently (RN-04 visual changes
    need supervised unlock)."""
    hits = 0
    for qml in _tv_qml_files():
        hits += len(RING6.findall(qml.read_text(encoding="utf-8")))
    assert hits == 37, f"{hits} ring-family bindings (locked at 37)"


@pytest.mark.parametrize("screen", SCREENS)
def test_screen_declares_focus_first(screen):
    text = (TV_DIR / screen).read_text(encoding="utf-8")
    assert "function focusFirst()" in text, f"{screen} lost its focusFirst() entry point"


def test_no_diag_markers_left():
    offenders = []
    for path in SRC_DIR.rglob("*"):
        if path.suffix not in (".py", ".qml"):
            continue
        if "DIAG(2026-12-22)" in path.read_text(encoding="utf-8", errors="ignore"):
            offenders.append(str(path.relative_to(SRC_DIR)))
    assert not offenders, "DIAG(2026-12-22) markers left in src: " + ", ".join(offenders)


def test_no_diag_object_left():
    text = (SRC_DIR / "tvshell.py").read_text(encoding="utf-8")
    assert "_Diag" not in text
    assert '"diag"' not in text


def test_shell_has_no_diagnostics_property():
    text = (TV_DIR / "TvShell.qml").read_text(encoding="utf-8")
    assert "diagnostics" not in text
    assert "diagReseed" not in text
