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
import time

from PySide6.QtCore import Property, QObject, Signal, Slot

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
        self._files: list[str] = []
        self._index = -1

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
        return 0 <= self._index < len(self._files)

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
        if not self.hasMedia:
            return ""
        return os.path.splitext(os.path.basename(self._files[self._index]))[0]

    @Property(str, notify=mediaChanged)
    def artist(self):
        return ""

    @Property(str, notify=mediaChanged)
    def album(self):
        return ""

    @Property(str, notify=mediaChanged)
    def artwork(self):
        return ""

    @Property(bool, notify=mediaChanged)
    def isAudio(self):
        return False

    @Property(int, notify=mediaChanged)
    def currentIndex(self):
        return self._index

    @Property(list, notify=mediaChanged)
    def queue(self):
        return [{"path": p, "title": os.path.splitext(os.path.basename(p))[0]} for p in self._files]

    @Property(int, notify=mediaChanged)
    def queueCount(self):
        return len(self._files)

    @Property(int)
    def videoWidth(self):
        return 0

    @Property(int)
    def videoHeight(self):
        return 0

    @Property(float)
    def videoFps(self):
        return 0.0

    @Property(str, notify=mediaChanged)
    def currentPath(self):
        return self._files[self._index] if self.hasMedia else ""

    @Property(int, notify=mediaChanged)
    def volume(self):
        return self._volume

    @volume.setter
    def volume(self, v):
        self._volume = max(0, min(100, int(v)))
        self.mediaChanged.emit()

    @Slot()
    def togglePlay(self): pass
    @Slot()
    def play(self): pass
    @Slot()
    def pause(self): pass
    @Slot()
    def stop(self): pass
    @Slot(int)
    def seek(self, ms): pass
    @Slot(int)
    def skip(self, ms): pass
    @Slot()
    def previous(self): pass
    @Slot()
    def next(self): pass
    @Slot(list, int)
    def openFiles(self, items, start=0):
        self._files = [str(i) for i in items]
        self._index = max(0, min(int(start), len(self._files) - 1)) if self._files else -1
        self.mediaChanged.emit()
    @Slot(str)
    def openUrl(self, url): pass
    @Slot(QObject)
    def addSink(self, sink): pass


class _Diag(QObject):
    """TEMPORARY on-device diagnostics (2026-12-22 G1 navigation investigation).

    The G1 report: D-pad arrows do not navigate and no focus ring is visible,
    while BACK works (the p4a qt-bootstrap activity double-back toast proves
    Android delivers keys). Qt Quick ignores key events entirely when no item
    holds activeFocus (QQuickDeliveryAgent::deliverKeyEvent), so the overlay in
    TvShell.qml reports: window activation, the focus-seed chain, who holds
    focus, and which keys reach QML while something is focused.

    Remove this class, its context property and every block marked
    DIAG(2026-12-22) (TvShell.qml, Home.qml) once the cause is confirmed."""

    keyChanged = Signal()
    focusChanged = Signal()
    stateChanged = Signal()

    def __init__(self):
        super().__init__()
        self._keys = 0
        self._last_key = "-"
        self._focus = "-"
        self._has_focus = False
        self._seeds = 0

    @Property(int, notify=keyChanged)
    def keyCount(self):
        return self._keys

    @Property(str, notify=keyChanged)
    def lastKey(self):
        return self._last_key

    @Property(str, notify=focusChanged)
    def focusNote(self):
        return self._focus

    @Property(bool, notify=focusChanged)
    def hasFocus(self):
        return self._has_focus

    @Property(int, notify=stateChanged)
    def seedCount(self):
        return self._seeds

    @Slot(str)
    def noteKey(self, label):
        self._keys += 1
        self._last_key = str(label)
        self.keyChanged.emit()

    @Slot(str)
    def noteFocus(self, who):
        # "" means "this item lost focus"; the last non-empty note wins.
        if who:
            self._focus = str(who)
            self._has_focus = True
        else:
            self._has_focus = False
        self.focusChanged.emit()

    @Slot()
    def noteSeed(self):
        self._seeds += 1
        self.stateChanged.emit()


class _TvCtl(QObject):
    """Dev control hook (REFRATA_TV_CONTROL=1): lets tools/fidelity.py drive the shell
    (switch tabs, open/close the player) from Python while ffmpeg captures the window.
    Never exposed in normal runs."""

    def __init__(self, root, player, demo, app):
        super().__init__()
        self._root, self._player, self._demo, self._app = root, player, demo, app

    @Slot(int)
    def setTab(self, i):
        self._root.setProperty("tab", i)

    @Slot(int)
    def play(self, idx):
        self._player.openFiles(self._demo, idx)
        self._root.setProperty("playerOpen", True)

    @Slot()
    def closePlayer(self):
        self._player.stop()
        self._root.setProperty("playerOpen", False)

    @Slot()
    def quit(self):
        self._app.quit()


def _demo_media() -> list[str]:
    """Playable files the harness put in the isolated data dir, in name order."""
    d = os.path.join(os.environ["REFRATA_DATA"], "demo")
    if not os.path.isdir(d):
        return []
    return sorted(os.path.join(d, f) for f in os.listdir(d) if f.lower().endswith(DEMO_EXT))


def build(argv=None):
    """Bootstrap the harness (app, settings, theme, player, QML engine, root window).
    Shared by run() and by tools/fidelity.py so both drive the exact same shell."""
    # Isolated data dir; REFRATA_DATA must be set BEFORE settings is imported because
    # settings.DATA_DIR resolves at import time. Callers that need their own dir (tests)
    # may preset it; otherwise the shared harness dir is used.
    os.environ.setdefault("REFRATA_DATA", os.path.join(tempfile.gettempdir(), "refrata4tv-tv-shell"))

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

    # The TV shell has no folder UI yet (Ajustes lands in S4): the harness always points the
    # library at the demo folder — everything else in it (demoMedia, history guarantee, queue
    # seed) reads that folder. It must NOT fall through to the settings DEFAULTS, which are the
    # user's real ~/Videos + ~/Music (settings.py): a fresh data dir would otherwise scan them
    # (observed 2026-12-15 during the step-3 metadata verification).
    demo_dir = os.path.join(os.environ["REFRATA_DATA"], "demo")
    if os.path.isdir(demo_dir) and settings.value("folders") != [demo_dir]:
        settings.setValue("folders", [demo_dir])
        print(f"tvshell: folders set to {demo_dir}", file=sys.stderr)

    # Harness behavior (documented in STATUS): guarantee demo history rows so the
    # history-driven screens (02 hero + shelf, 08 day sections) capture with rows in place.
    # Idempotent per path and never touches rows the real history already holds.
    store = settings._store
    demo = _demo_media()
    if demo:
        now = time.time()
        for i, p in enumerate(demo):
            if store.get(p):
                continue
            title = os.path.splitext(os.path.basename(p))[0]
            length = 3600_000 + i * 120_000
            pos = int(length * (0.2 + 0.15 * (i % 4)))
            store.played(p, title, now - i * 86400 - 3600)   # staggered days -> 08 sections
            store.set_position(p, pos, length, done=(i % 3 == 0))
        print("tvshell: demo history ensured", file=sys.stderr)

    try:
        from .engine import Engine
        player = Engine(settings)
    except Exception as exc:   # no libVLC here: keep the shell loadable with a stub  # noqa: BLE001
        print(f"tvshell: engine unavailable ({exc}); using stub player", file=sys.stderr)
        player = _StubPlayer()
        # Harness behavior (stub only): queue the demo folder so queue-driven screens (06)
        # capture with rows in place. The real engine starts empty until playback opens.
        demo = _demo_media()
        if demo:
            player.openFiles(demo, 0)

    engine = QQmlApplicationEngine()
    ctx = engine.rootContext()
    ctx.setContextProperty("settings", settings)
    ctx.setContextProperty("theme", theme)
    ctx.setContextProperty("player", player)
    ctx.setContextProperty("demoMedia", _demo_media())
    try:
        from .library import Library
        lib = Library(settings)
        lib.rescan()   # the seed above predates the Library; scan once now
        ctx.setContextProperty("library", lib)
    except Exception as exc:   # a broken library must not take the shell down  # noqa: BLE001
        print(f"tvshell: library unavailable ({exc})", file=sys.stderr)
        ctx.setContextProperty("library", None)
    ctx.setContextProperty("titleSuffix", os.environ.get("REFRATA_TV_TITLE_SUFFIX", ""))
    # DIAG(2026-12-22): temporary on-device diagnostics object (see _Diag). Remove with the
    # marked blocks in ui/tv/TvShell.qml + ui/tv/Home.qml once the navigation cause is confirmed.
    # The context holds the property, not a Python reference (same contract as settings/theme):
    # a temporary here would be GC'd right after this call and every diag.* binding would see
    # null. Keep it alive on the engine object, which every caller of build() holds.
    diag = _Diag()
    ctx.setContextProperty("diag", diag)
    engine._diag = diag   # keep-alive anchor (DIAG)
    engine.load(QUrl.fromLocalFile(str(vlcpath.ui_dir() / "tv" / "TvShell.qml")))
    if not engine.rootObjects():
        print("tvshell: failed to load ui/tv/TvShell.qml", file=sys.stderr)
        return None

    # The client rect settles a few event-loop iterations after load (Qt final geometry);
    # the delta compensation for the design canvas happens in run(), once it settles.
    # settings/theme must stay alive for the whole run: the QML context holds the
    # properties, not Python references — dropping them here nulls the bindings.
    return app, engine, player, engine.rootObjects()[0], settings, theme


def _fix_client_size(root) -> None:
    """The design canvas is the CLIENT area, but on Windows Qt leaves the client a frame
    short of the QML width/height (measured 2026-12-15: QML 1920x1080 -> client 1912x1049).
    Compensate with the measured delta once the geometry settles, so the client is exactly
    1920x1080 (tools/fidelity.py diffs captures against that canvas)."""
    import ctypes
    from ctypes import wintypes
    u = ctypes.windll.user32
    cr = wintypes.RECT()
    u.GetClientRect(int(root.winId()), ctypes.byref(cr))
    dw, dh = 1920 - (cr.right - cr.left), 1080 - (cr.bottom - cr.top)
    if dw > 0 or dh > 0:
        root.setProperty("width", 1920 + dw)
        root.setProperty("height", 1080 + dh)


def run(argv=None) -> int:
    built = build(argv)
    if built is None:
        return 1
    app, _engine, player, root, _settings, _theme = built

    if sys.platform == "win32":
        from PySide6.QtCore import QTimer
        QTimer.singleShot(800, lambda: _fix_client_size(root))

    # Control file (REFRATA_TV_CONTROL_FILE): tools/fidelity.py drives a real harness
    # process (real event loop, so the window paints) by appending JSON commands, one
    # per line: {"cmd": "tab"|"play", "value": int} or {"cmd": "close"} / {"cmd": "quit"}.
    ctl_file = os.environ.get("REFRATA_TV_CONTROL_FILE")
    if ctl_file:
        from pathlib import Path

        from PySide6.QtCore import QTimer
        ctl_file = Path(ctl_file)
        ctl = _TvCtl(root, player, _demo_media(), app)
        pos = 0

        def _poll():
            nonlocal pos
            try:
                with open(ctl_file, encoding="utf8") as f:
                    lines = f.read().splitlines()
            except OSError:
                return
            for line in lines[pos:]:
                line = line.strip()
                if not line:
                    continue
                import json
                try:
                    cmd = json.loads(line)
                except ValueError:
                    continue
                if cmd.get("cmd") == "tab":
                    ctl.setTab(int(cmd.get("value", 0)))
                elif cmd.get("cmd") == "play":
                    ctl.play(int(cmd.get("value", 0)))
                elif cmd.get("cmd") == "close":
                    ctl.closePlayer()
                elif cmd.get("cmd") == "quit":
                    app.quit()
                print(f"tvshell ctl: {cmd}", file=sys.stderr)   # tools/fidelity.py reads this
            pos = len(lines)

        timer = QTimer()
        timer.interval = 200
        timer.timeout.connect(_poll)
        timer.start()

        # tools/fidelity.py finds this window's HWND here (no EnumWindows from the tool:
        # GetWindowTextW can block on unrelated desktop windows).
        if sys.platform == "win32":
            hwnd_file = ctl_file.with_name(ctl_file.stem + "-hwnd.txt")
            try:
                hwnd_file.write_text(str(int(root.winId())), encoding="utf8")
            except OSError:
                pass

    return app.exec()


if __name__ == "__main__":
    sys.exit(run())