import QtQuick
import QtQuick.Layouts
import "../"   // directory import: VideoPipeline (QML imports take no file path with ../)

// Frame 16 · Player · vídeo (glass overlay: back, -10s/play/+10s cluster, title block, seek
// row, volume pill) + frame 21 · buffering (scrim 0.70, controls hidden, accent spinner +
// "Loading…"). The picture is the upstream video pipeline (VideoPipeline.qml): libVLC decodes
// to sinks (Engine.addSink), all Refrata GPU features off here = one plain VideoOutput.
// D-pad: OK play/pause · ←→ ±10s · ↑↓ volume · Back sai (controls auto-hide after 4 s).
Item {
    id: ov
    anchors.fill: parent
    focus: true

    signal backRequested()

    property bool controlsVisible: true
    property bool volPill: false
    // frame 16 info line: EXT · WxH · fps (the Engine has no videoInfo string; the desktop
    // PlayerView assembles the same parts from videoWidth/Height/Fps)
    readonly property string infoLine: {
        var parts = []
        var p = player.currentPath
        if (p && p.indexOf("://") < 0) parts.push(p.split(".").pop().toUpperCase())
        if (player.videoWidth > 0 && !player.isAudio) parts.push(player.videoWidth + " × " + player.videoHeight)
        if (player.videoFps > 0 && !player.isAudio) parts.push(Math.round(player.videoFps) + " fps")
        return parts.join("  ·  ")
    }
    Timer {
        id: hideTimer
        interval: 4000
        onTriggered: if (player.state === "playing") ov.controlsVisible = false
    }
    Timer {
        id: volTimer
        interval: 2000
        onTriggered: ov.volPill = false
    }
    function wake() {
        ov.controlsVisible = true;
        hideTimer.restart();
    }

    // ---- picture (opaque backdrop first: with no frame yet the shell must not show
    // through the overlay — frame 16's video area is fully covered by design) ----
    Rectangle { anchors.fill: parent; color: theme.bg }
    VideoPipeline {
        id: vp
        anchors.fill: parent
        Component.onCompleted: player.addSink(vp.videoSink)
    }

    // ---- buffering (frame 21) ----
    Rectangle {
        anchors.fill: parent
        color: theme.bg
        opacity: 0.70
        visible: player.state === "loading"
        Column {
            anchors.centerIn: parent
            spacing: 20
            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 72; height: 72
                Rectangle { anchors.fill: parent; radius: 36; color: "transparent"; border.width: 5; border.color: theme.accent; opacity: 0.25 }
                Item {
                    id: spin
                    anchors.fill: parent
                    Rectangle { width: 6; height: 22; radius: 3; color: theme.accent; anchors.horizontalCenter: parent.horizontalCenter }
                    RotationAnimator on rotation {
                        running: player.state === "loading"
                        from: 0; to: 360
                        duration: 900
                        loops: Animation.Infinite
                    }
                }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Loading…"; color: theme.text; font.pixelSize: 28 }
        }
    }

    // ---- controls (frame 16) ----
    Item {
        id: controls
        anchors.fill: parent
        opacity: ov.controlsVisible ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 160 } }

        // back, top-left
        Rectangle {
            x: 48; y: 40
            width: 64; height: 64
            radius: 32
            color: theme.glassStrong
            Text { anchors.centerIn: parent; text: "←"; color: theme.text; font.pixelSize: 26 }
        }

        // volume pill, top-right (shown while adjusting)
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 48
            anchors.top: parent.top
            anchors.topMargin: 40
            width: volTrack.implicitWidth + 150
            height: 56
            radius: 28
            color: theme.glassStrong
            visible: ov.volPill
            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12
                Item {
                    id: volTrack
                    Layout.preferredWidth: 120
                    Layout.fillHeight: true
                    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 4; radius: 2; color: theme.strokeStrong
                        Rectangle { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; width: parent.width * player.volume / 100; height: 4; radius: 2; color: theme.accent } }
                }
                Text { text: player.volume + "%"; color: theme.text; font.pixelSize: 20 }
                Text { text: "🔊"; color: theme.text; font.pixelSize: 20 }
            }
        }

        // centre cluster: -10s / play-pause / +10s
        Row {
            anchors.centerIn: parent
            spacing: 28
            Rectangle {
                width: 88; height: 88; radius: 44
                anchors.verticalCenter: parent.verticalCenter
                color: theme.glassStrong
                Text { anchors.centerIn: parent; text: "−10s"; color: theme.text; font.pixelSize: 22 }
            }
            Rectangle {
                width: 112; height: 112; radius: 56
                anchors.verticalCenter: parent.verticalCenter
                color: theme.glassStrong
                border.width: 1; border.color: theme.strokeStrong
                Text { anchors.centerIn: parent; text: player.playing ? "⏸" : "▶"; color: theme.text; font.pixelSize: 34 }
            }
            Rectangle {
                width: 88; height: 88; radius: 44
                anchors.verticalCenter: parent.verticalCenter
                color: theme.glassStrong
                Text { anchors.centerIn: parent; text: "+10s"; color: theme.text; font.pixelSize: 22 }
            }
        }

        // bottom stack: title block, seek row, action row
        ColumnLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 48
            spacing: 20

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                Text { text: "REPRODUZINDO AGORA"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: player.title !== "" ? player.title : player.currentPath
                    color: theme.text
                    font.pixelSize: 44
                    font.weight: Font.Bold
                    font.family: theme.tvDisplayFont
                }
                Text {
                    visible: ov.infoLine !== ""
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: ov.infoLine
                    color: theme.textDim
                    font.pixelSize: 20
                }
            }

            // seek row: current · track+knob · total
            RowLayout {
                Layout.fillWidth: true
                spacing: 16
                Text { text: fmt(player.time); color: theme.accent; font.pixelSize: 22 }
                Item {
                    Layout.fillWidth: true
                    height: 24
                    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 6; radius: 3; color: theme.strokeStrong
                        Rectangle { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; height: 6; radius: 3;
                                    width: player.seekable ? parent.width * player.time / player.length : 0; color: theme.accent } }
                    Rectangle { anchors.verticalCenter: parent.verticalCenter
                                x: player.seekable ? Math.max(0, Math.min(parent.width - 18, parent.width * player.time / player.length - 9)) : 0
                                width: 18; height: 18; radius: 9; color: theme.accent }
                }
                Text { text: fmt(player.length); color: theme.textDim; font.pixelSize: 22 }
            }

            // action row (prev/next now; Faixas/Velocidade/Sono + right group land with frame 17)
            RowLayout {
                Layout.fillWidth: true
                spacing: 16
                Rectangle { width: 64; height: 64; radius: 32; color: "transparent"; border.width: 1; border.color: theme.strokeStrong; focus: true
                    Text { anchors.centerIn: parent; text: "⏮"; color: theme.text; font.pixelSize: 24 }
                    Rectangle { anchors.fill: parent; radius: 32; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                    Keys.onReturnPressed: player.previous()
                    Keys.onEnterPressed: player.previous()
                    Keys.onLeftPressed: player.skip(-10000)
                    Keys.onRightPressed: player.skip(10000) }
                Rectangle { width: 64; height: 64; radius: 32; color: "transparent"; border.width: 1; border.color: theme.strokeStrong; focus: true
                    Text { anchors.centerIn: parent; text: "⏭"; color: theme.text; font.pixelSize: 24 }
                    Rectangle { anchors.fill: parent; radius: 32; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                    Keys.onReturnPressed: player.next()
                    Keys.onEnterPressed: player.next()
                    Keys.onLeftPressed: player.skip(-10000)
                    Keys.onRightPressed: player.skip(10000) }
            }
        }
    }

    function fmt(ms) {
        var s = Math.max(0, Math.floor(ms / 1000))
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60
        var mm = h > 0 ? (m < 10 ? "0" + m : "" + m) : "" + m
        return (h > 0 ? h + ":" : "") + mm + ":" + (r < 10 ? "0" + r : "" + r)
    }

    Keys.onLeftPressed: { player.skip(-10000); ov.wake() }
    Keys.onRightPressed: { player.skip(10000); ov.wake() }
    Keys.onUpPressed: { player.volume = Math.min(100, player.volume + 5); ov.volPill = true; volTimer.restart(); ov.wake() }
    Keys.onDownPressed: { player.volume = Math.max(0, player.volume - 5); ov.volPill = true; volTimer.restart(); ov.wake() }
    Keys.onReturnPressed: { player.togglePlay(); ov.wake() }
    Keys.onEnterPressed: { player.togglePlay(); ov.wake() }
    Keys.onEscapePressed: ov.backRequested()

    Connections {
        target: player
        function onStateChanged() { ov.wake() }
    }
}