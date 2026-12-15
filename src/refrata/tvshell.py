"""Desktop harness for the Android TV shell (S1 increment) — implementation phase.

The TV app targets Android (Qt for Android, S0.1 — `docs/04-backend.md` §5). Until that
toolchain exists, this harness runs the same TV QML shell (`ui/tv/TvShell.qml`) in a
1920x1080 desktop window with the **keyboard standing in for the D-pad** (arrows navigate,
Enter/OK selects, Esc/Back leaves), so the TV navigation, focus model, 10-foot scale and
>=56px targets can be exercised now. Minimal by design: `settings` + `theme` only — no
engine/libVLC, no desktop-only modules (tray/winassoc/hdrout), isolated data dir so a test
run never touches real user data.

Run:  python -m refrata.tvshell
"""
from __future__ import annotations

import os
import sys
import tempfile


def run(argv=None) -> int:
    # Isolated data dir; REFRATA_DATA must be set BEFORE settings is imported because
    # settings.DATA_DIR resolves at import time.
    os.environ["REFRATA_DATA"] = os.path.join(tempfile.gettempdir(), "refrata4tv-tv-shell")

    from PySide6.QtCore import QUrl
    from PySide6.QtQml import QQmlApplicationEngine
    from PySide6.QtWidgets import QApplication

    from .settings import Settings
    from .theme import Theme
    from .vlcpath import ui_dir

    # QApplication (widgets), matching __main__: with a bare QGuiApplication the QML
    # context properties evaluate null at binding time (verified 2026-12-15).
    app = QApplication.instance() or QApplication(argv or sys.argv)
    settings = Settings()
    theme = Theme(settings)

    engine = QQmlApplicationEngine()
    ctx = engine.rootContext()
    ctx.setContextProperty("settings", settings)
    ctx.setContextProperty("theme", theme)
    engine.load(QUrl.fromLocalFile(str(ui_dir() / "tv" / "TvShell.qml")))
    if not engine.rootObjects():
        print("tvshell: failed to load ui/tv/TvShell.qml", file=sys.stderr)
        return 1
    return app.exec()


if __name__ == "__main__":
    sys.exit(run())