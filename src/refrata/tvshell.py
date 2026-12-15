"""Desktop harness for the Android TV shell (S1/S3 increments) — implementation phase.

The TV app targets Android (Qt for Android, S0.1 — `docs/04-backend.md` §5). Until that
toolchain exists, this harness runs the same TV QML shell (`ui/tv/TvShell.qml`) in a
1920x1080 desktop window with the **keyboard standing in for the D-pad** (arrows navigate,
Enter/OK selects, Esc/Back leaves, OK opens the player), so the TV navigation, focus model,
10-foot scale and >=56px targets can be exercised now. S3 adds playback: the upstream
`Engine` (libVLC via `vlcpath`) is exposed as `player` and the overlay renders the picture
through `ui/VideoPipeline.qml`. Demo media (if any) is read from `$REFRATA_DATA/demo`;
generate some with `python tools/make_test_media.py`. When no libVLC is reachable a stub
player keeps the shell loadable. Isolated data dir so a test run never touches user data.

Run:  python -m refrata.tvshell
"""
from __future__ import annotations

import os
import sys
import tempfile

from PySide6.QtCore import Property, QObject, Signal

DEMO_EXT = (".mp4", ".mkv", ".gif", ".wav", ".ts", ".m3u8")


class _StubPlayer(QObject):
    """Minimal `player` stand-in when no libVLC is reachable: the shell still loads and the
    overlay opens, but nothing decodes. Same names the TV QML binds to."""

    stateChanged = Signal()
    timeChanged = Signal()
    lengthChanged = Signal()
    mediaChanged = Signal()

    def __init__(self):
        super().__init__()
        self._state, self._time, self._length, self._volume = "idle", 0, 0, 80

    @Property(str, notify=stateChanged)
    def state(self):
        return self._state

    @state.setter
    def state(self, v):
        self._state = v
        self.stateChanged.emit()

    @Property(bool, notify=stateChanged)
    def playing(self):
        return self._state == "playing"

    @Property(bool, notify=mediaChanged)
    def hasMedia(self):
        return False

    @Property(int, notify=timeChanged)
    def time(self):
        return self._time

    @Property(int, notify=lengthChanged)
    def length(self):
        return self._length

    @Property(bool, notify=lengthChanged)
    def seekable(self):
        return self._length > 0

    @Property(str, notify=mediaChanged)
    def title(self):
        return ""

    @Property(str, notify=mediaChanged)
    def videoInfo(self):
        return ""

    @Property(str, notify=mediaChanged)
    def currentPath(self):
        return ""

    @Property(int, notify=mediaChanged)
    def volume(self):
        return self._volume

    @volume.setter
    def volume(self, v):
        self._volume = max(0, min(100, int(v)))
        self.mediaChanged.emit()

    def togglePlay(self): pass
    def play(self): pass
    def pause(self): pass
    def stop(self): pass
    def seek(self, ms): pass
    def skip(self, ms): pass
    def openFiles(self, items, start=0): pass
    def openUrl(self, url): pass
    def addSink(self, sink): pass


def _demo_media() -> list[str]:
    """Playable files the harness put in the isolated data dir, in name order."""
    d = os.path.join(os.environ["REFRATA_DATA"], "demo")
    if not os.path.isdir(d):
        return []
    return sorted(os.path.join(d, f) for f in os.listdir(d) if f.lower().endswith(DEMO_EXT))


def run(argv=None) -> int:
    # Isolated data dir; REFRATA_DATA must be set BEFORE settings is imported because
    # settings.DATA_DIR resolves at import time.
    os.environ["REFRATA_DATA"] = os.path.join(tempfile.gettempdir(), "refrata4tv-tv-shell")

    from PySide6.QtCore import QUrl
    from PySide6.QtQml import QQmlApplicationEngine
    from PySide6.QtWidgets import QApplication

    from . import vlcpath
    from .settings import Settings
    from .theme import Theme

    vlcpath.configure()   # point python-vlc at a libVLC before anything imports it

    # QApplication (widgets), matching __main__: with a bare QGuiApplication the QML
    # context properties evaluate null at binding time (verified 2026-12-15).
    app = QApplication.instance() or QApplication(argv or sys.argv)
    settings = Settings()
    theme = Theme(settings)

    try:
        from .engine import Engine
        player = Engine(settings)
    except Exception as exc:   # no libVLC here: keep the shell loadable with a stub  # noqa: BLE001
        print(f"tvshell: engine unavailable ({exc}); using stub player", file=sys.stderr)
        player = _StubPlayer()

    engine = QQmlApplicationEngine()
    ctx = engine.rootContext()
    ctx.setContextProperty("settings", settings)
    ctx.setContextProperty("theme", theme)
    ctx.setContextProperty("player", player)
    ctx.setContextProperty("demoMedia", _demo_media())
    engine.load(QUrl.fromLocalFile(str(vlcpath.ui_dir() / "tv" / "TvShell.qml")))
    if not engine.rootObjects():
        print("tvshell: failed to load ui/tv/TvShell.qml", file=sys.stderr)
        return 1
    return app.exec()


if __name__ == "__main__":
    sys.exit(run())