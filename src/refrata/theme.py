"""Design tokens exposed to QML as the `theme` context property."""
from PySide6.QtCore import Property, QObject, Signal
from PySide6.QtGui import QColor, QFontDatabase

from .i18n import N_

ACCENTS = [
    (N_("Laranja"), "#FF7A2F"),
    (N_("Coral"), "#FF5A5F"),
    (N_("Azul"), "#3E91FF"),
    (N_("Índigo"), "#6C63FF"),
    (N_("Menta"), "#22C3A6"),
    (N_("Âmbar"), "#E8A33D"),
    (N_("Rosa"), "#F25C9A"),
    (N_("Grafite"), "#8E8E93"),
]

PALETTES = {
    # Dark only (ADR-0002): the light palette was removed on 2026-12-14 — the TV app is dark-first.
    "dark": {
        "bg": "#0C0D10", "bgAlt": "#111216", "surface": "#17181D", "surface2": "#1F2026",
        "surface3": "#2A2B32", "text": "#F5F5F7", "textDim": "#A3A3AD", "textFaint": "#6A6A74",
        "stroke": "#14FFFFFF", "strokeStrong": "#26FFFFFF", "glass": "#B3181A20",
        "glassStrong": "#E61A1B21", "shadow": "#99000000", "inverse": "#F5F5F7", "inverseText": "#111214",
        "scrim": "#CC0C0D10",
    },
}


def _reduce_motion() -> bool:
    import os
    forced = os.environ.get("REFRATA_REDUCE_MOTION")
    if forced is not None:
        return forced == "1"
    try:
        import ctypes
        on = ctypes.c_int(1)
        # SPI_GETCLIENTAREAANIMATION: the "Show animations in Windows" switch
        if ctypes.windll.user32.SystemParametersInfoW(0x1042, 0, ctypes.byref(on), 0):
            return not on.value
    except (AttributeError, OSError):
        pass
    return False


def _bundled_icon_font() -> str:
    """Fluent UI System Icons (MIT), cut down to the app's icons: Segoe Fluent Icons is Windows-only."""
    from .vlcpath import resources_dir
    fid = QFontDatabase.addApplicationFont(str(resources_dir() / "fonts" / "FluentSystemIcons-Refrata.ttf"))
    fams = QFontDatabase.applicationFontFamilies(fid) if fid >= 0 else []
    return fams[0] if fams else "Sans Serif"


class Theme(QObject):
    changed = Signal()

    def __init__(self, settings, parent=None):
        super().__init__(parent)
        self._s = settings
        # read by many bindings: kept ready instead of asking the settings (and making a QColor) each time
        self._reduce = _reduce_motion()
        self._cache()
        settings.changed.connect(self._on_setting)
        fams = set(QFontDatabase.families())
        segoe = next((f for f in ("Segoe Fluent Icons", "Segoe MDL2 Assets") if f in fams), "")
        self._icon_set = "segoe" if segoe else "fluent"
        self._icon_font = segoe or _bundled_icon_font()
        # TV surface typeface (see tvDisplayFont): the bundled Inter variable font, one family,
        # weights via QFont.weight (DirectWrite maps them onto the variable axis).
        from .vlcpath import resources_dir
        fid = QFontDatabase.addApplicationFont(str(resources_dir() / "fonts" / "InterVariable.ttf"))
        fams = QFontDatabase.applicationFontFamilies(fid) if fid >= 0 else []
        self._tv_font = "Inter" if "Inter" in fams else (fams[0] if fams else "")
        # Windows' own type first; elsewhere the common UI fonts of Linux desktops and macOS
        self._display_font = next((f for f in ("Segoe UI Variable Display", "Segoe UI Variable", "Inter", "Segoe UI",
                                                "SF Pro Display", "Noto Sans", "Cantarell", "Ubuntu") if f in fams), "Sans Serif")
        self._text_font = next((f for f in ("Segoe UI Variable Text", "Segoe UI Variable", "Segoe UI", "Inter",
                                             "SF Pro Text", "Noto Sans", "Cantarell", "Ubuntu") if f in fams), "Sans Serif")

    def _cache(self):
        # Dark only (ADR-0002): no light palette, no theme switch — the TV app is always dark.
        self._dark = True
        self._colors = {k: QColor(v) for k, v in PALETTES["dark"].items()}
        a = QColor(self._s.value("accent"))
        soft = QColor(a)
        soft.setAlphaF(0.16)
        lum = 0.299 * a.redF() + 0.587 * a.greenF() + 0.114 * a.blueF()
        self._accent, self._accent_soft = a, soft
        self._on_accent = QColor("#141414" if lum > 0.72 else "#FFFFFF")

    def _on_setting(self, key):
        # Only the accent is a styling input now; the theme is dark-only (ADR-0002).
        if key == "accent":
            self._cache()
            self.changed.emit()

    def _p(self):
        return PALETTES["dark"]

    def _tok(name, sig=changed):
        return Property(QColor, lambda self: self._colors[name], notify=sig)

    bg = _tok("bg")
    bgAlt = _tok("bgAlt")
    surface = _tok("surface")
    surface2 = _tok("surface2")
    surface3 = _tok("surface3")
    text = _tok("text")
    textDim = _tok("textDim")
    textFaint = _tok("textFaint")
    stroke = _tok("stroke")
    strokeStrong = _tok("strokeStrong")
    glass = _tok("glass")
    glassStrong = _tok("glassStrong")
    shadow = _tok("shadow")
    inverse = _tok("inverse")
    inverseText = _tok("inverseText")
    scrim = _tok("scrim")
    del _tok

    @Property(bool, constant=True)
    def reduceMotion(self):
        """Windows "Mostrar animações" off (Acessibilidade › Efeitos visuais): skip big movements."""
        return self._reduce

    @Property(bool, notify=changed)
    def dark(self):
        return self._dark

    @Property(QColor, notify=changed)
    def accent(self):
        return self._accent

    @Property(QColor, notify=changed)
    def accentSoft(self):
        return self._accent_soft

    @Property(QColor, notify=changed)
    def onAccent(self):
        return self._on_accent

    @Property(list, constant=True)
    def accents(self):
        return [{"name": n, "color": c} for n, c in ACCENTS]

    @Property(str, constant=True)
    def iconFont(self):
        return self._icon_font

    @Property(str, constant=True)
    def iconSet(self):
        """Which glyph table ui/Icon.qml uses: "segoe" (Windows) or "fluent" (bundled font)."""
        return self._icon_set

    @Property(str, constant=True)
    def displayFont(self):
        return self._display_font

    @Property(str, constant=True)
    def textFont(self):
        return self._text_font

    @Property(str, constant=True)
    def tvDisplayFont(self):
        """TV surface typeface: the frozen TV frames render with Inter, bundled (OFL) so the
        harness — and later Android — draw the same glyphs as the reference. The desktop stack
        (Segoe UI Variable first, spec line 69) keeps governing the desktop baseline."""
        return self._tv_font or self._display_font

    @Property(str, constant=True)
    def tvTextFont(self):
        return self._tv_font or self._text_font
