"""Regression locks for the W-FIX-3 startup budget (2026-12-23).

The Qt application class is platform-conditional: Android runs on QGuiApplication so
importing QtWidgets (libQt6Widgets + plugin registration) stays off the cold-start
path; desktop keeps QApplication (the 2026-12-15 harness finding). These tests lock
the selection without booting a Qt app.
"""
from __future__ import annotations

import pytest

from refrata.tvshell import _application_class

ANDROID_MARKERS = ("ANDROID_ROOT", "ANDROID_ARGUMENT", "ANDROID_DATA")


@pytest.mark.parametrize("marker", ANDROID_MARKERS)
def test_android_marker_selects_qgui(monkeypatch, marker):
    for other in ANDROID_MARKERS:
        if other != marker:
            monkeypatch.delenv(other, raising=False)
    monkeypatch.setenv(marker, "/system")
    cls = _application_class()
    assert cls.__name__ == "QGuiApplication", (
        f"{marker} set must select QGuiApplication (widgets off the Android startup path)"
    )


def test_no_android_marker_selects_qapplication(monkeypatch):
    for marker in ANDROID_MARKERS:
        monkeypatch.delenv(marker, raising=False)
    cls = _application_class()
    assert cls.__name__ == "QApplication", (
        "desktop must keep QApplication (bare QGuiApplication nulled the QML context "
        "properties at binding time on 2026-12-15)"
    )
