import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

// Refrata4TV — Android TV shell (S1). Top bar + one screen per tab (frames 02–08 live in
// ui/tv/*.qml). Runs on desktop via tvshell.py until the S0.1 Qt-for-Android toolchain;
// the keyboard stands in for the D-pad (arrows navigate, Enter/OK selects, Esc/Back leaves).
// 10-foot UI: type >=24px, targets >=56px, dark-only tokens from `theme` (ADR-0002 / RN-04).
Controls.ApplicationWindow {
    id: win
    // Android applies density scaling to logical units: a fixed 1920 window overflows a
    // 320-dpi screen (1920 dp = 3840 px) and clips the right half. Fill the logical screen
    // there and let the canvas below scale; desktop keeps the frozen 1920x1080 window.
    width: Qt.platform.os === "android" ? Screen.width : 1920
    height: Qt.platform.os === "android" ? Screen.height : 1080
    visible: true
    // ASCII-only title: tools/fidelity.py captures this window by exact title via ffmpeg gdigrab.
    // The env suffix keeps concurrent harness instances distinguishable by title.
    title: "Refrata4TV - TV shell (desktop harness, keyboard = D-pad)"
           + (typeof titleSuffix !== "undefined" && titleSuffix !== "" ? " " + titleSuffix : "")
    color: theme.bg

    // Design tab order (frames 02–08 + 09 Ajustes placeholder).
    readonly property var tabs: ["Início", "Vídeos", "Músicas", "A seguir", "Histórico", "Streams", "Ajustes"]
    property int tab: 0

    // Density-resistant canvas: the frozen 1920x1080 frame scales to the logical screen.
    // Desktop (density 1) -> scale 1:1, frozen geometry and fidelity captures unchanged.
    readonly property real canvasScale: Math.min(win.width / 1920, win.height / 1080)

    function tabFile(t) {
        return ["Home.qml", "Videos.qml", "Music.qml", "Queue.qml", "History.qml", "Streams.qml", "Settings.qml"][t];
    }
    function leave() {
        if (win.tab === 0) Qt.quit();   // Back on the first tab leaves (design frames 02–08)
        else win.tab = 0;
    }

    // ---- search overlay (W-FIX-4a, frames 22/23): above the screens, under the top bar ----
    property bool searchOpen: false
    function openSearch() { win.searchOpen = true; }
    function closeSearch() {
        win.searchOpen = false;   // the Loader unmounts Search.qml (query resets)
        Qt.callLater(function () { win.focusScreen(); });   // re-seed the screen under it
    }
    function focusSearch() {
        var it = searchLoader.item;
        if (it && it.focusFirst !== undefined) it.focusFirst();
    }

    // ---- player (S3): overlay over the screens; Back closes it first, then leaves ----
    property bool playerOpen: false
    function esc() {
        if (win.playerOpen) win.closePlayer();
        else if (win.searchOpen) win.closeSearch();
        else win.leave();
    }
    function openPlayer(idx) {
        if (typeof demoMedia === "undefined" || demoMedia.length === 0) {
            toast.show("Sem mídia de demo em REFRATA_DATA/demo");
            return;
        }
        player.openFiles(demoMedia, idx || 0);
        win.playerOpen = true;
    }
    // S2: real paths from the library/history — one file, or a queue starting at idx
    function playPath(p) {
        if (!p) { win.openPlayer(0); return; }
        player.openFiles([p], 0);
        win.playerOpen = true;
    }
    function playList(paths, idx) {
        if (!paths || paths.length === 0) { win.openPlayer(idx); return; }
        player.openFiles(paths, idx || 0);
        win.playerOpen = true;
    }
    function closePlayer() {
        player.stop();
        win.playerOpen = false;
    }
    // Down from the tab row: give focus to the loaded screen. Screens that want a
    // specific entry point declare `function focusFirst()` (W2 focus model).
    function focusScreen() {
        var it = screenLoader.item;
        if (!it) return;
        if (it.focusFirst !== undefined) {
            it.focusFirst();
        } else {
            // W-FIX-1 (2026-12-22, G1 on-device): a screen without a declared entry point gets
            // its first focusable descendant (declaration order) — never the screen root: an
            // inert root swallows the arrows and shows no ring (observed on-device: focus fell
            // to the root and in-page navigation was dead).
            var f = firstFocusable(it);
            if (f) f.forceActiveFocus();
        }
    }

    function firstFocusable(it) {
        if (!it) return null;
        if (it.focus && it.visible && it.enabled && it.width > 0 && it.height > 0) return it;
        for (var i = 0; i < it.children.length; i++) {
            var f = firstFocusable(it.children[i]);
            if (f) return f;
        }
        return null;
    }

    // W2: initial focus always visible. On Android the window activation may run after
    // component completion, so the focus chain is never seeded (observed 2026-12-17/18:
    // no item held activeFocus, every arrow key dead). Re-seed on every activation.
    onActiveChanged: {
        if (win.active && !win.playerOpen)
            Qt.callLater(function () {
                // With the search open the screen under the overlay must NOT take focus
                // (its ring would be invisible and the keys would land hidden).
                if (win.searchOpen) win.focusSearch();
                else win.focusScreen();
            });
    }

    // The screen canvas IS the design frame: screens place content at canvas coordinates and the
    // top bar (part of every frozen frame) overlays the first 96px on top of them.
    // The canvas scales to the logical screen (canvasScale) so the frozen frame renders whole
    // on any density; on Android the window fills the screen and scale shrinks 1920->logical.
    Item {
        id: canvas
        width: 1920
        height: 1080
        scale: win.canvasScale
        transformOrigin: Item.Center
        anchors.centerIn: parent
        // Escape bubbles up from the focused screen item (the screen Loader no longer
        // owns focus, so its own Escape handler moved here).
        Keys.onEscapePressed: win.esc()

        Item {
            anchors.fill: parent

        // ---- Top bar (replaces the desktop Sidebar; design frames 02–08) ----
        // z 3: stays visible above the search overlay (frames 22/23 keep the top bar).
        Rectangle {
            z: 3
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 96
            color: theme.bg

            RowLayout {
                anchors.left: parent.left
                anchors.leftMargin: 80
                anchors.verticalCenter: parent.verticalCenter
                spacing: 44   // design: brand right edge 128, first tab hit starts 172

                // brand mark — design 23:182: 48x48 @(80,24), a monitor glyph composed of the
                // frame's own vectors at their design offsets (128:270-275): screen outline
                // (128:272), gradient bars (128:273/275), glow triangle (128:274), hinge dot
                // (128:271) and stand (128:270). Image origins compensate each vector's ink
                // inset inside its viewBox so the ink lands on the node offset.
                Rectangle {
                    width: 48
                    height: 48
                    radius: 12
                    color: "transparent"
                    Image { x: 5.25; y: 8.25; width: 38.625; height: 27.375; source: "assets/brand-monitor.svg" }
                    Image { x: 6.25; y: 20.625; width: 10.5; height: 1.5; source: "assets/brand-bar-left.svg" }
                    Image { x: 30; y: 20.625; width: 9.75; height: 1.5; source: "assets/brand-bar-right.svg" }
                    Image { x: 11.8125; y: 7.6875; width: 26.625; height: 27.375; source: "assets/brand-triangle.svg" }
                    Image { x: 22.5; y: 34.125; width: 3; height: 3; source: "assets/brand-dot.svg" }
                    Image { x: 15.75; y: 36.75; width: 16.5; height: 1.875; source: "assets/brand-stand.svg" }
                }

                Repeater {
                    id: tabRep
                    model: win.tabs
                    delegate: Rectangle {
                        required property int index
                        required property string modelData
                        height: 56   // design hit-nav y=20 h=56
                        width: tabLabel.implicitWidth + 36
                        radius: 12
                        color: "transparent"
                        focus: true
                        objectName: "tab-" + index   // focus identity (regression anchor)
                        scale: activeFocus ? 1.03 : 1.0
                        Behavior on scale { NumberAnimation { duration: 90 } }

                        Text {
                            id: tabLabel
                            anchors.centerIn: parent
                            text: modelData
                            color: (win.tab === index || activeFocus) ? theme.text : theme.textDim
                            font.pixelSize: 24
                            font.weight: Font.DemiBold
                            font.family: theme.tvTextFont
                        }
                        Rectangle {   // active-tab accent underline
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 0
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 32
                            height: 4
                            radius: 2
                            color: theme.accent
                            visible: win.tab === index
                        }
                        Rectangle {   // focus ring (3px accent)
                            anchors.fill: parent
                            radius: 12
                            color: "transparent"
                            border.width: parent.activeFocus ? 6 : 0
                            border.color: theme.accent
                        }

                        Keys.onLeftPressed: if (index > 0) tabRep.itemAt(index - 1).forceActiveFocus()
                        Keys.onRightPressed:
                            if (index < win.tabs.length - 1) tabRep.itemAt(index + 1).forceActiveFocus()
                            else searchHit.forceActiveFocus()   // last tab hands over to the lupa
                        Keys.onDownPressed: if (win.searchOpen) win.focusSearch(); else win.focusScreen()
                        Keys.onReturnPressed: win.tab = index
                        Keys.onEnterPressed: win.tab = index
                        Keys.onEscapePressed: win.esc()
                    }
                }
            }

            // Search button (frozen 150:376 lupa-hit-56 @(1768,20) 56x56 + icon 32 @(1780,32)).
            // OK opens the search overlay (W-FIX-4a); accent icon + outline while open
            // (census: "lupa da top bar em estado ativo (outline Brasa)").
            Rectangle {
                id: searchHit
                x: 1768; y: 20
                width: 56; height: 56
                radius: 28
                color: "transparent"
                focus: true
                objectName: "top-search"   // focus identity (regression anchor)
                Image {
                    anchors.centerIn: parent
                    width: 32; height: 32
                    source: win.searchOpen ? "assets/search-accent.svg" : "assets/search.svg"
                }
                Rectangle {   // focus ring (W-FIX-2 family); 2px accent outline while open
                    anchors.fill: parent
                    radius: 28
                    color: "transparent"
                    border.width: parent.activeFocus ? 6 : (win.searchOpen ? 2 : 0)
                    border.color: theme.accent
                }
                // Reachable from the last tab (RIGHT) and back to it (LEFT); DOWN
                // enters the page under the overlay (or the field while open).
                Keys.onLeftPressed: tabRep.itemAt(win.tabs.length - 1).forceActiveFocus()
                Keys.onRightPressed: if (win.searchOpen) win.focusSearch(); else win.focusScreen()
                Keys.onDownPressed: if (win.searchOpen) win.focusSearch(); else win.focusScreen()
                Keys.onReturnPressed: win.openSearch()
                Keys.onEnterPressed: win.openSearch()
            }
        }

        // ---- Screen body (one QML file per tab, frames 02–08): whole canvas, under the bar ----
        Loader {
            id: screenLoader
            anchors.fill: parent
            z: 1
            // focus: false — a focusable Loader steals the focus chain from the loaded
            // screen, so arrows died inside screens on Android (observed 2026-12-17:
            // ENTER never fired the CTA handler). The loaded screen owns focus now;
            // Escape bubbles up to the canvas Item below.
            source: win.tabFile(win.tab)
            // screens that can start playback declare `signal playRequested(string path)`
            // and/or `signal playListRequested(var paths, int idx)`
            onLoaded: {
                if (!item) return;
                if (item.playRequested !== undefined)
                    item.playRequested.connect(function (p) { win.playPath(p) });
                if (item.playListRequested !== undefined)
                    item.playListRequested.connect(function (paths, i) { win.playList(paths, i) });
                if (item.tabsFocusRequested !== undefined)
                    item.tabsFocusRequested.connect(function () { tabRep.itemAt(0).forceActiveFocus() });
                // W-FIX-4b: Ajustes pills UP -> top bar (last tab), so the bar (and the
                // lupa after RIGHT) stays reachable from the settings screen.
                if (item.topBarFocusRequested !== undefined)
                    item.topBarFocusRequested.connect(function () {
                        tabRep.itemAt(win.tabs.length - 1).forceActiveFocus();
                    });
                // W-FIX-1 (2026-12-22): seed focus as soon as a screen loads — the old chain
                // only re-seeded on window activation, so a tab switch left the new screen
                // unfocused (on-device: focus null inside the page).
                Qt.callLater(function () { win.focusScreen(); });
            }
        }

        // ---- Search overlay (W-FIX-4a, frames 22/23): above the screens, under the top bar ----
        Loader {
            id: searchLoader
            anchors.fill: parent
            z: 2
            active: win.searchOpen
            source: win.searchOpen ? "Search.qml" : ""
            onLoaded: {
                if (!item) return;
                if (item.playRequested !== undefined)
                    item.playRequested.connect(function (p) { win.playPath(p) });
                if (item.closeRequested !== undefined)
                    item.closeRequested.connect(win.closeSearch);
            }
        }
    }

    // ---- player overlay above the screens: video stage (frame 16/21) or the music
    // stage (frame 18) while the current item is sound only ----
    // Routing is deterministic: the engine flags known-audio files (isAudio), and the
    // extension list also covers items the engine has not classified yet (and the stub
    // player, which has no libVLC) so captures/tests route the same way everywhere.
    readonly property var audioExts: [".mp3", ".flac", ".wav", ".m4a", ".aac", ".ogg", ".opus",
                                      ".wma", ".alac", ".aiff", ".ape", ".mka", ".mid", ".midi",
                                      ".amr", ".ac3", ".dts"]
    readonly property bool musicStage: {
        // Guard: the binding can re-evaluate during teardown, after the context
        // property is gone (observed offscreen at shutdown: "isAudio of null").
        if (!player) return false;
        if (player.isAudio) return true;
        var p = (player.currentPath || "").toLowerCase();
        return audioExts.some(function (e) { return p.endsWith(e); });
    }
    Loader {
        anchors.fill: parent
        z: 50
        active: win.playerOpen
        source: win.playerOpen ? (win.musicStage ? "MusicPlayer.qml" : "PlayerOverlay.qml") : ""
        onLoaded: {
            if (!item) return;
            if (item.backRequested !== undefined) item.backRequested.connect(win.closePlayer);
            item.forceActiveFocus();
        }
    }

    // ---- Toast (selection feedback) ----
    Rectangle {
        id: toast
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter
        width: toastLabel.implicitWidth + 48
        height: 56
        radius: 28
        color: theme.glassStrong
        border.width: 1
        border.color: theme.strokeStrong
        visible: false
        opacity: 0

        property alias text: toastLabel.text
        function show(msg) {
            toastLabel.text = msg;
            toast.visible = true;
            toast.opacity = 1;
            hideTimer.restart();
        }
        Timer {
            id: hideTimer
            interval: 1600
            onTriggered: { toast.opacity = 0; toast.visible = false; }
        }

        Text {
            id: toastLabel
            anchors.centerIn: parent
            color: theme.text
            font.pixelSize: 22
            font.family: theme.tvTextFont
        }
    }

    }
}