import QtQuick

// Frame 18 · Player · música (13:239), geometry taken node by node from the frozen frame:
// header 100/140/200 centred; carousel anchored on the centre cover at x=1010 (the frame's
// own anchor - the cover row sits 50px right of canvas centre in the design), covers
// 340/260/200 by distance, 60px edge gaps, vertical centres on y=510, centre ring 3px accent;
// track title y=730; glass dock 1400x96 r32 @(260,830) with prev 56 @(18), play 78 accent
// with glow rings centred @(121,48), next 56 @(168), well 790x60 @(240,18) (cover 44, title,
// eq 4 bars, "m / t" right-aligned, progress 766x3), shuffle/repeat/queue 48 @(1052/1108/1164),
// volume 44 @(1220) + bar 110x5 @(1272). Icons come from ui/Icon.qml (the project glyph set).
// D-pad: OK play/pause · arrows ±10s / volume · Back leaves.
Item {
    id: mp
    anchors.fill: parent
    focus: true

    signal backRequested()

    // ---- backdrop: bg + the frame's own glow, exported from Figma WITH its gaussian blur
    // (QtSvg does not support feGaussianBlur, so the asset is a baked PNG; design bounds
    // x 210..1710, y 0..1080 — the frame clips the blur's top). Asset is half-res; the
    // gradient is smooth, upscale is lossless in practice.
    Rectangle { anchors.fill: parent; color: theme.bg }
    Image {
        x: 210
        y: 0
        width: 1500
        height: 1080
        source: "assets/glow.png"
        fillMode: Image.Stretch
        smooth: true
    }

    // ---- header (13:241/242/243) ----
    Text {
        anchors.top: parent.top
        anchors.topMargin: 100
        anchors.horizontalCenter: parent.horizontalCenter
        text: "OUVINDO AGORA"
        color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 3
    }
    Text {
        anchors.top: parent.top
        anchors.topMargin: 140
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 320
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        text: player.album !== "" ? player.album : (player.title !== "" ? player.title : "-")
        color: theme.text; font.pixelSize: 44; font.weight: Font.Light; font.family: theme.tvDisplayFont
    }
    Text {
        anchors.top: parent.top
        anchors.topMargin: 200
        anchors.horizontalCenter: parent.horizontalCenter
        text: (player.artist !== "" ? player.artist + " · " : "")
              + (player.queueCount > 1 ? (player.currentIndex + 1) + " de " + player.queueCount : "agora")
        color: theme.textDim; font.pixelSize: 20
    }

    // ---- cover carousel (13:244..248): centre cover anchored x=1010, centres y=510 ----
    Repeater {
        id: coversRep
        model: player.queueCount
        delegate: Item {
            required property int index
            readonly property int dist: Math.abs(index - player.currentIndex)
            readonly property int size: dist === 0 ? 340 : dist === 1 ? 260 : 200
            // edge-to-edge gap 60: centre(+-1) = 1010+-360, centre(+-2) = 1010+-650
            readonly property real cx: 1010 + (dist === 1 ? (index < player.currentIndex ? -360 : 360)
                                                           : dist === 2 ? (index < player.currentIndex ? -650 : 650) : 0)
            x: cx - size / 2
            y: 510 - size / 2
            width: size
            height: size
            visible: dist <= 2
            Rectangle {
                anchors.fill: parent
                radius: 24
                color: theme.surface2
                border.width: parent.dist === 0 ? 3 : 0
                border.color: theme.accent
                Image {
                    anchors.fill: parent
                    anchors.margins: parent.dist === 0 ? 3 : 0
                    source: parent.dist === 0 ? player.artwork : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: source !== ""
                }
                Image {   // W-UX (2026-12-22, user): a cover without artwork shows the
                           // traditional line-art note (same glyph family/style as the hero
                           // and dock icons), never an empty square.
                    anchors.centerIn: parent
                    width: parent.width * 0.22
                    height: parent.width * 0.22
                    source: "assets/note28.svg"
                    visible: !(parent.dist === 0 && player.artwork !== "")
                }
            }
            Keys.onLeftPressed: if (index > 0) coversRep.itemAt(index - 1).forceActiveFocus()
            Keys.onRightPressed: if (index < coversRep.count - 1) coversRep.itemAt(index + 1).forceActiveFocus()
        }
    }

    // ---- current track title (13:249: y=730, 28px Semibold) ----
    Text {
        anchors.top: parent.top
        anchors.topMargin: 730
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 320
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        text: player.title !== "" ? player.title : player.currentPath
        color: theme.text; font.pixelSize: 28; font.weight: Font.Light
    }

    // ---- glass dock (38:298: 1400x96 r32 @(260,830)); children at design offsets ----
    Rectangle {
        id: dock
        width: 1400
        height: 96
        radius: 32
        color: theme.glass
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 154          // 1080 - (830 + 96)

        // prev (38:299: 56 r28 @(278,850) -> dock-relative 18,20)
        Rectangle {
            x: 18; y: 20
            width: 56; height: 56
            radius: 28
            color: theme.glassStrong
            focus: true
            Image { anchors.centerIn: parent; width: 24; height: 24; source: "assets/prev.svg" }
            Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
            Keys.onReturnPressed: player.previous()
            Keys.onEnterPressed: player.previous()
        }

        // play: the frame's glow-ring SVGs (38:304/303) + accent disc (38:305), centre (121,48)
        Item {
            x: 82; y: 9
            width: 78; height: 78
            Image { anchors.centerIn: parent; width: 78; height: 78; source: "assets/ring-78.png" }
            Image { anchors.centerIn: parent; width: 114; height: 114; source: "assets/ring-66.png" }  // export bounds include the -36% glow spread
            Rectangle {
                id: playBtn
                anchors.centerIn: parent
                width: 54; height: 54; radius: 27
                color: theme.accent
                focus: true
                Image { anchors.centerIn: parent; width: 20; height: 20; source: player.playing ? "assets/pause.svg" : "assets/play.svg" }
                Rectangle { anchors.fill: parent; radius: 27; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.text }
                Keys.onReturnPressed: player.togglePlay()
                Keys.onEnterPressed: player.togglePlay()
            }
        }

        // next (38:309: 56 @(428,850) -> 168,20)
        Rectangle {
            x: 168; y: 20
            width: 56; height: 56
            radius: 28
            color: theme.glassStrong
            focus: true
            Image { anchors.centerIn: parent; width: 24; height: 24; source: "assets/next.svg" }
            Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
            Keys.onReturnPressed: player.next()
            Keys.onEnterPressed: player.next()
        }

        // now-playing well (38:313: 790x60 r18 @(500,848) -> 240,18)
        Rectangle {
            x: 240; y: 18
            width: 790; height: 60
            radius: 18
            color: "#6B000000"
            Rectangle {   // cover 44 r10 (38:314 @(512,856) -> 12,8)
                x: 12; y: 8
                width: 44; height: 44
                radius: 10
                color: theme.surface2
                Image { anchors.fill: parent; anchors.margins: 2; source: player.artwork; fillMode: Image.PreserveAspectCrop; visible: source !== "" }
                Image { anchors.centerIn: parent; width: 20; height: 20; source: "assets/note.svg"; visible: player.artwork === "" }
            }
            Text {   // title (38:319 @(568,854) -> 68,6)
                x: 68; y: 6
                width: 240
                elide: Text.ElideRight
                text: player.title !== "" ? player.title : player.currentPath
                color: theme.text; font.pixelSize: 20; font.weight: Font.Light
            }
            Text {   // artist · album (38:320 @(568,878) -> 68,30)
                x: 68; y: 30
                width: 240
                elide: Text.ElideRight
                text: [player.artist, player.album].filter(Boolean).join(" · ") !== "" ? [player.artist, player.album].filter(Boolean).join(" · ") : "-"
                color: theme.textDim; font.pixelSize: 16
            }
            Row {    // equalizer (38:321..324: 4 bars 4px @(816..837), centres ~y=882 -> well 34)
                x: 316; y: 22
                height: 24
                spacing: 3
                Repeater {
                    model: [10, 20, 14, 24]
                    delegate: Rectangle {
                        required property int index
                        required property var modelData
                        width: 4; radius: 2
                        color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.85)
                        height: modelData
                        anchors.verticalCenter: parent.verticalCenter
                        SequentialAnimation on height {
                            running: player.playing && !theme.reduceMotion
                            loops: Animation.Infinite
                            NumberAnimation { to: modelData * 0.4; duration: 300 + index * 90 }
                            NumberAnimation { to: Math.min(24, modelData * 1.3); duration: 380 + index * 70 }
                        }
                    }
                }
            }
            Text {   // time (38:325: right-aligned ending x=1016 -> 516, y=868 -> 20)
                x: 366; y: 20
                width: 150
                horizontalAlignment: Text.AlignRight
                text: fmt(player.time) + " / " + fmt(player.length)
                color: theme.textDim; font.pixelSize: 16; font.weight: Font.Medium
            }
            Rectangle {   // progress (38:326/327: 766x3 @(512,902) -> 12,54)
                x: 12; y: 54
                width: 766; height: 3; radius: 2; color: "#1FFFFFFF"
                Rectangle {
                    anchors.left: parent.left; height: 3; radius: 2
                    width: player.seekable ? 766 * player.time / player.length : 0
                    color: theme.accent
                }
            }
        }

        // right group: shuffle / repeat / queue (38:328/331/334: 48 r24 @(1312/1368/1424,854))
        Repeater {
            model: ["shuffle", "repeat", "queue"]
            delegate: Rectangle {
                required property int index
                required property string modelData
                x: 1052 + index * 56; y: 24
                width: 48; height: 48
                radius: 24
                color: theme.glassStrong
                Image { anchors.centerIn: parent; width: 24; height: 24; source: "assets/" + modelData + ".svg" }
            }
        }

        // volume (38:338: 44 r22 @(1480,856) -> 1220,26) + bar (38:342/343: 110x5 @(1532,876) -> 1272,46)
        Rectangle {
            x: 1220; y: 26
            width: 44; height: 44
            radius: 22
            color: theme.glassStrong
            Image { anchors.centerIn: parent; width: 22; height: 22; source: "assets/volume.svg" }
        }
        Item {
            x: 1272; y: 46
            width: 110; height: 5
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 5; radius: 3; color: "#40FFFFFF"
                Rectangle { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; height: 5; radius: 3
                            width: parent.width * player.volume / 100; color: "#B3F5F5F7" } }
        }
    }

    function fmt(ms) {
        var s = Math.max(0, Math.floor(ms / 1000))
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60
        var mm = h > 0 ? (m < 10 ? "0" + m : "" + m) : "" + m
        return (h > 0 ? h + ":" : "") + mm + ":" + (r < 10 ? "0" + r : "" + r)
    }

    Keys.onLeftPressed: { player.skip(-10000) }
    Keys.onRightPressed: { player.skip(10000) }
    Keys.onUpPressed: player.volume = Math.min(100, player.volume + 5)
    Keys.onDownPressed: player.volume = Math.max(0, player.volume - 5)
    Keys.onReturnPressed: player.togglePlay()
    Keys.onEnterPressed: player.togglePlay()
    Keys.onEscapePressed: mp.backRequested()
}