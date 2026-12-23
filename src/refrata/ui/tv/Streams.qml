import QtQuick

// Frame 07 · Streams (19:192), geometry node by node from the frozen frame:
// header REDE/Streams/sub at 150/186/262; paste card 1760x210 @(80,330) r24 with heading
// @(120,366), input 1336x64 r32 @(120,430) (link icon 24 + placeholder), Colar 124x64 @(1480,430),
// Reproduzir 172x64 @(1628,430); "Streams recentes" @(80,600); rows 1760x72 @(80,660/744/828) with
// globe box 44 @(16,14), url @(80,24), time right-aligned (ends 115px from the row's right edge).
// Icons are the frame's own vectors (assets/). On-screen keyboard lands with the streams slice.
Item {
    id: root

    signal playRequested(string url)

    // W-FIX-1 (2026-12-22): focus entry point — the URL input field (first control).
    function focusFirst() { inputField.forceActiveFocus(); }

    readonly property var recents: [
        { u: "https://www.youtube.com/watch?v=dQw4w9WgXcQ", w: "há 2 horas" },
        { u: "https://exemplo.com/live/stream.m3u8", w: "ontem" },
        { u: "rtsp://192.168.0.20:554/cam1", w: "há 3 dias" }
    ]

    // ---- header (19:215/216/217) ----
    Text {
        x: 80; y: 150
        text: "REDE"
        color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2
    }
    Text {
        x: 80; y: 186
        text: "Streams"
        color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.tvDisplayFont
    }
    Text {
        x: 80; y: 262
        text: "YouTube, Vimeo e outros sites · HTTP, HLS, RTSP, RTMP, SMB — tudo o que o VLC abre"
        color: theme.textDim; font.pixelSize: 20
    }

    // ---- paste card (19:218: 1760x210 @(80,330)) ----
    Rectangle {
        x: 80; y: 330
        width: 1760; height: 210
        radius: 24
        color: theme.surface

        Text {   // 19:219 @(120,366)
            x: 40; y: 36
            text: "Cole um link ou endereço de rede"
            color: theme.text; font.pixelSize: 28; font.weight: Font.Bold
        }
        Rectangle {   // 19:220: input 1336x64 @(120,430) -> card-relative (40,100)
            x: 40; y: 100
            width: 1336; height: 64
            radius: 32
            color: theme.bg
            border.width: inputField.activeFocus ? 2 : 1
            border.color: inputField.activeFocus ? theme.accent : theme.strokeStrong
            focus: true
            id: inputField
            objectName: "streams-url"   // focus identity (regression anchor)
            Image {   // 22:212 link 24 @(144,450) -> (24,20)
                x: 24; y: 20
                width: 24; height: 24
                source: "assets/link.svg"
            }
            Text {   // 19:221 @(184,450) -> (64,20)
                x: 64; y: 20
                width: 1240
                elide: Text.ElideRight
                text: "https://www.youtube.com/watch?v=…  ou  https://exemplo.com/video.m3u8"
                color: theme.textFaint; font.pixelSize: 20
            }
        }
        Rectangle {   // 49:120 Colar 124x64 @(1480,430) -> card-relative (1400,100)
            x: 1400; y: 100
            width: 124; height: 64
            radius: 32
            color: theme.surface2
            focus: true
            Image { x: 24; y: 22; width: 20; height: 20; source: "assets/clipboard.svg" }
            Text { x: 54; y: 21; text: "Colar"; color: theme.text; font.pixelSize: 20; font.weight: Font.Medium }
            Rectangle { anchors.fill: parent; radius: 32; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
        }
        Rectangle {   // 49:126 Reproduzir 172x64 @(1628,430) -> card-relative (1548,100)
            x: 1548; y: 100
            width: 172; height: 64
            radius: 32
            color: theme.accent
            focus: true
            Image { x: 24; y: 22; width: 20; height: 20; source: "assets/play.svg" }
            Text { x: 54; y: 21; text: "Reproduzir"; color: theme.onAccent; font.pixelSize: 20; font.weight: Font.Light }
            Rectangle { anchors.fill: parent; radius: 32; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.text }
            Keys.onReturnPressed: root.playRequested("https://")
            Keys.onEnterPressed: root.playRequested("https://")
        }
    }

    // ---- recents (19:226 @(80,600); rows 19:227/231/235) ----
    Text {
        x: 80; y: 600
        text: "Streams recentes"
        color: theme.text; font.pixelSize: 32; font.weight: Font.Bold; font.family: theme.tvDisplayFont
    }
    Repeater {
        id: recRep
        model: root.recents
        delegate: Rectangle {
            required property int index
            required property var modelData
            objectName: "stream-" + index   // focus identity (regression anchor)
            x: 80; y: 660 + index * 84
            width: 1760; height: 72
            radius: 16
            color: theme.surface
            focus: true
            Rectangle {   // globe box 44 @(16,14)
                x: 16; y: 14
                width: 44; height: 44
                radius: 22
                color: theme.surface2
                Image { anchors.centerIn: parent; width: 20; height: 20; source: "assets/globe.svg" }
            }
            Text {   // url @(80,24)
                x: 80; y: 24
                width: 1300
                elide: Text.ElideRight
                text: modelData.u
                color: theme.text; font.pixelSize: 20
            }
            Text {   // time, right-aligned ending 115px from the row edge
                anchors.right: parent.right
                anchors.rightMargin: 115
                y: 26
                text: modelData.w
                color: theme.textDim; font.pixelSize: 18
            }
            Rectangle { anchors.fill: parent; radius: 16; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
            Keys.onUpPressed: if (index > 0) recRep.itemAt(index - 1).forceActiveFocus()
            Keys.onDownPressed: if (index < root.recents.length - 1) recRep.itemAt(index + 1).forceActiveFocus()
            Keys.onReturnPressed: root.playRequested(modelData.u)
            Keys.onEnterPressed: root.playRequested(modelData.u)
        }
    }
}