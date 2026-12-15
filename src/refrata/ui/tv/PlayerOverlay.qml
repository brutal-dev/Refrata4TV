import QtQuick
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

    // ---- controls (13:180), node by node: back 64 @(80,60); centre cluster 72/96/72 at
    // (808,504)/(912,492)/(1040,504) with 16px skip labels; title block 700/736/800; seek row
    // y=846 (time @(80), track 1520x6 @(160,852), knob 18, total @(1700)); action row y=900
    // (prev @(80), next @(144), Faixas 150 @(216), Velocidade 170 @(378), Sono 130 @(560),
    // A seguir 168 @(1480), quick toggles 56 @(1656/1720/1784)); volume pill 320x56 @(1520,28);
    // hint @(80,1030) 16px. The mock's HDR10+/codec chips are omitted: the engine carries no
    // HDR/codec metadata yet.
    Item {
        id: controls
        anchors.fill: parent
        opacity: ov.controlsVisible ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 160 } }

        // back, top-left (13:183 @(80,60) 64x64; glyph is the frame's own "←" text, 13:184)
        Rectangle {
            x: 80; y: 60
            width: 64; height: 64
            radius: 32
            color: theme.glassStrong
            focus: true
            Text { anchors.centerIn: parent; text: "←"; color: theme.text; font.pixelSize: 28 }
            Rectangle { anchors.fill: parent; radius: 32; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            Keys.onReturnPressed: ov.backRequested()
            Keys.onEnterPressed: ov.backRequested()
        }

        // volume pill, top-right (36:348 @(1520,28) 320x56; track 180x5 @(28,26); "100%" 16 @(216,18);
        // speaker 48 @(264,4) with 22 icon @(13,13))
        Rectangle {
            x: 1520; y: 28
            width: 320; height: 56
            radius: 28
            color: theme.glassStrong
            visible: ov.volPill
            Item {   // track 36:349 @(1548,54) 180x5 -> pill-relative (28,26)
                x: 28; y: 26
                width: 180; height: 5
                Rectangle { anchors.fill: parent; radius: 2.5; color: theme.strokeStrong }
                Rectangle { anchors.left: parent.left; height: 5; radius: 2.5;
                            width: 180 * player.volume / 100; color: theme.accent }
            }
            Text { x: 216; y: 18; text: player.volume + "%"; color: theme.text; font.pixelSize: 16 }
            Image { x: 277; y: 17; width: 22; height: 22; source: "assets/volume22.svg" }
        }

        // centre cluster: -10s 72 @(808,504) / play 96 @(912,492) / +10s 72 @(1040,504)
        Rectangle {
            x: 808; y: 504
            width: 72; height: 72
            radius: 36
            color: theme.glassStrong
            focus: true
            Text { anchors.centerIn: parent; text: "−10s"; color: theme.text; font.pixelSize: 16 }
            Rectangle { anchors.fill: parent; radius: 36; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            Keys.onReturnPressed: { player.skip(-10000); ov.wake() }
            Keys.onEnterPressed: { player.skip(-10000); ov.wake() }
        }
        Rectangle {
            x: 912; y: 492
            width: 96; height: 96
            radius: 48
            color: theme.glassStrong
            focus: true
            Image { anchors.centerIn: parent; width: 36; height: 36
                    source: player.playing ? "assets/pause36.svg" : "assets/play.svg" }
            Rectangle { anchors.fill: parent; radius: 48; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            Keys.onReturnPressed: { player.togglePlay(); ov.wake() }
            Keys.onEnterPressed: { player.togglePlay(); ov.wake() }
        }
        Rectangle {
            x: 1040; y: 504
            width: 72; height: 72
            radius: 36
            color: theme.glassStrong
            focus: true
            Text { anchors.centerIn: parent; text: "+10s"; color: theme.text; font.pixelSize: 16 }
            Rectangle { anchors.fill: parent; radius: 36; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            Keys.onReturnPressed: { player.skip(10000); ov.wake() }
            Keys.onEnterPressed: { player.skip(10000); ov.wake() }
        }

        // title block (36:306/307/308 at 700/736/800; the mock's HDR/codec chips at 796 are
        // omitted — no HDR/codec metadata on the engine yet)
        Text { x: 80; y: 700; text: "REPRODUZINDO AGORA"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
        Text {
            x: 80; y: 736
            width: 1200
            elide: Text.ElideRight
            text: player.title !== "" ? player.title : player.currentPath
            color: theme.text
            font.pixelSize: 44
            font.weight: Font.Bold
            font.family: theme.tvDisplayFont
        }
        Text {
            x: 80; y: 800
            width: 1200
            elide: Text.ElideRight
            visible: ov.infoLine !== ""
            text: ov.infoLine
            color: theme.textDim; font.pixelSize: 20
        }

        // seek row (36:311 @(80,846); 36:312 track @(160,852) 1520x6; 36:314 knob 18 @(546,846);
        // 36:315 total @(1700,846))
        Text { x: 80; y: 846; text: fmt(player.time); color: theme.accent; font.pixelSize: 20 }
        Item {
            x: 160; y: 846
            width: 1520; height: 18
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 1520; height: 6; radius: 3; color: theme.strokeStrong
                Rectangle { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; height: 6; radius: 3;
                            width: player.seekable ? 1520 * player.time / player.length : 0; color: theme.accent } }
            Rectangle { anchors.verticalCenter: parent.verticalCenter
                        x: player.seekable ? Math.max(0, Math.min(1520 - 18, 1520 * player.time / player.length - 9)) : 0
                        width: 18; height: 18; radius: 9; color: theme.accent }
        }
        Text { x: 1700; y: 846; text: fmt(player.length); color: theme.textDim; font.pixelSize: 20 }

        // action row y=900: 56x56 icon buttons + labelled buttons (icons 24, labels 18 @(y918))
        Row {
            x: 80; y: 900
            spacing: 8
            Rectangle {   // prev @(80,900) 56 (36:316)
                width: 56; height: 56; radius: 28
                color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                focus: true
                Image { anchors.centerIn: parent; width: 24; height: 24; source: "assets/prev.svg" }
                Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                Keys.onReturnPressed: player.previous()
                Keys.onEnterPressed: player.previous()
            }
            Rectangle {   // next @(144,900) 56 (36:320)
                width: 56; height: 56; radius: 28
                color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                focus: true
                Image { anchors.centerIn: parent; width: 24; height: 24; source: "assets/next.svg" }
                Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                Keys.onReturnPressed: player.next()
                Keys.onEnterPressed: player.next()
            }
        }
        Row {
            x: 216; y: 900
            spacing: 12
            Rectangle {   // Faixas 150x56 @(216,900) (36:324; icon 24 @(247,916), label @(279,918))
                width: 150; height: 56; radius: 28
                color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                focus: true
                Image { x: 31; y: 16; width: 24; height: 24; source: "assets/tracks.svg" }
                Text { x: 63; y: 18; text: "Faixas"; color: theme.text; font.pixelSize: 18 }
                Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            }
            Rectangle {   // Velocidade 170x56 @(378,900) (36:328; icon @(399,916), label @(431,918))
                width: 170; height: 56; radius: 28
                color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                focus: true
                Image { x: 21; y: 16; width: 24; height: 24; source: "assets/speed.svg" }
                Text { x: 53; y: 18; text: "Velocidade"; color: theme.text; font.pixelSize: 18 }
                Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            }
            Rectangle {   // Sono 130x56 @(560,900) (36:332; icon @(586.5,916), label @(618.5,918))
                width: 130; height: 56; radius: 28
                color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                focus: true
                Image { x: 26; y: 16; width: 24; height: 24; source: "assets/sleep.svg" }
                Text { x: 58; y: 18; text: "Sono"; color: theme.text; font.pixelSize: 18 }
                Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            }
        }
        Rectangle {   // A seguir 168x56 @(1480,900) (36:337; icon @(1512.5,916), label @(1544.5,918))
            x: 1480; y: 900
            width: 168; height: 56
            radius: 28
            color: "transparent"; border.width: 1; border.color: theme.strokeStrong
            focus: true
            Image { x: 32; y: 16; width: 24; height: 24; source: "assets/queue-next.svg" }
            Text { x: 64; y: 18; text: "A seguir"; color: theme.text; font.pixelSize: 18 }
            Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            Keys.onReturnPressed: ov.backRequested()
            Keys.onEnterPressed: ov.backRequested()
        }
        Repeater {   // quick toggles 56x56 @(1656/1720/1784,900): shuffle / repeat / cast
            model: ["assets/shuffle24.svg", "assets/repeat24.svg", "assets/cast.svg"]
            delegate: Rectangle {
                required property int index
                required property string modelData
                x: 1656 + index * 64; y: 900
                width: 56; height: 56
                radius: 28
                color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                focus: true
                Image { anchors.centerIn: parent; width: 24; height: 24; source: modelData }
                Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            }
        }

        // hint (13:204 @(80,1030) h19 -> 16px)
        Text {
            x: 80; y: 1030
            text: "D-pad: OK play/pause · ←→ ±10s · ↑↓ volume · Menu painéis · Back sai. Controles somem após 4s."
            color: theme.textDim; font.pixelSize: 16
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