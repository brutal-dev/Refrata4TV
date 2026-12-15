"""Backend slice S1 (ADR-0002): the TV theme is dark-only.

Guards the dark-only conversion of ``src/refrata/theme.py``:
- the light palette is gone;
- the dark tokens match the frozen baseline (``design/baseline/dark/``);
- Brasa (#FF7A2F) is the brand accent;
- ``Theme._cache`` forces dark even if a stale ``"light"`` setting is present.
"""
from PySide6.QtCore import QObject, Signal
from PySide6.QtGui import QColor

from refrata.theme import ACCENTS, PALETTES, Theme


def test_light_palette_removed():
    # ADR-0002: dark-only — the light palette was removed on 2026-12-14.
    assert "light" not in PALETTES
    assert set(PALETTES) == {"dark"}


def test_dark_tokens_match_frozen_baseline():
    dark = PALETTES["dark"]
    assert dark["bg"] == "#0C0D10"
    assert dark["bgAlt"] == "#111216"
    assert dark["surface"] == "#17181D"
    assert dark["surface2"] == "#1F2026"
    assert dark["surface3"] == "#2A2B32"
    assert dark["text"] == "#F5F5F7"
    assert dark["textDim"] == "#A3A3AD"
    assert dark["textFaint"] == "#6A6A74"


def test_brand_accent_is_brasa():
    # Brasa #FF7A2F is the brand accent (docs/brand.md) and the first (default) one.
    colors = [color for _name, color in ACCENTS]
    assert "#FF7A2F" in colors
    assert ACCENTS[0][1] == "#FF7A2F"


class _FakeSettings(QObject):
    """Minimal stand-in for ``settings.py``: ``Theme`` reads value('theme'/'accent')."""

    changed = Signal(str)

    def __init__(self, theme="dark", accent="#FF7A2F"):
        super().__init__()
        self._data = {"theme": theme, "accent": accent}

    def value(self, key, default=None):
        return self._data.get(key, default)


def test_theme_forces_dark_only(qapp):
    # Dark-only: even a stale "light" setting must not enable a light palette.
    # Checks the _cache result directly; the QML-facing properties are stage-5.
    t = Theme(_FakeSettings(theme="light"))
    assert t._dark is True
    assert t._colors["bg"].name().lower() == QColor("#0C0D10").name().lower()
    assert t._colors["surface"].name().lower() == QColor("#17181D").name().lower()