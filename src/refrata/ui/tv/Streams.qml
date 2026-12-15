import QtQuick
import QtQuick.Layouts

// Frame 07 · Streams: URL field (focus = accent border) + recent streams.
// On-screen TV keyboard lands with the streams slice; mock recents until S2.
Item {
    id: root

    signal playRequested(string url)

    readonly property var recents: [
        { u: "https://www.youtube.com/watch?v=dQw4w9WgXcQ", w: "há 2 horas" },
        { u: "https://exemplo.com/live/stream.m3u8", w: "ontem" },
        { u: "rtsp://192.168.0.20:554/cam1", w: "há 3 dias" }
    ]

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 48
        spacing: 20

        ColumnLayout { spacing: 6
            Text { text: "REDE"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
            Text { text: "Streams"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.displayFont }
            Text { text: "YouTube, Vimeo e outros sites · HTTP, HLS, RTSP, RTMP, SMB — tudo o que o VLC abre"; color: theme.textDim; font.pixelSize: 22 }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 150
            radius: 20
            color: theme.surface
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 28
                spacing: 16
                Text { text: "Cole um link ou endereço de rede"; color: theme.text; font.pixelSize: 28; font.weight: Font.Bold }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    Rectangle {
                        Layout.fillWidth: true
                        height: 64
                        radius: 32
                        color: theme.bg
                        border.width: activeFocus ? 2 : 1
                        border.color: activeFocus ? theme.accent : theme.strokeStrong
                        focus: true
                        RowLayout { anchors.fill: parent; anchors.margins: 20; spacing: 10
                            Text { text: "🔗"; color: theme.textDim; font.pixelSize: 20 }
                            Text { text: "https://www.youtube.com/watch?v=…  ou  https://exemplo.com/video.m3u8"; color: theme.textFaint; font.pixelSize: 20; elide: Text.ElideRight }
                        }
                    }
                    Rectangle { width: pasteT.implicitWidth + 40; height: 56; radius: 28; color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                        Text { id: pasteT; anchors.centerIn: parent; text: "📋  Colar"; color: theme.text; font.pixelSize: 20 } }
                    Rectangle { width: playT.implicitWidth + 40; height: 56; radius: 28; color: theme.accent
                        Text { id: playT; anchors.centerIn: parent; text: "▶  Reproduzir"; color: theme.onAccent; font.pixelSize: 20; font.weight: Font.DemiBold } }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 12
            Text { text: "Streams recentes"; color: theme.text; font.pixelSize: 32; font.weight: Font.Bold; font.family: theme.displayFont }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10
                Repeater {
                    id: recRep
                    model: root.recents
                    delegate: Rectangle {
                        required property int index
                        required property var modelData
                        Layout.fillWidth: true
                        height: 64
                        radius: 12
                        color: theme.surface
                        focus: true
                        RowLayout { anchors.fill: parent; anchors.margins: 14; spacing: 12
                            Rectangle { width: 40; height: 40; radius: 20; color: theme.surface2
                                Text { anchors.centerIn: parent; text: "🌐"; color: theme.accent; font.pixelSize: 18 } }
                            Text { text: modelData.u; color: theme.text; font.pixelSize: 20; elide: Text.ElideRight }
                            Item { Layout.fillWidth: true }
                            Text { text: modelData.w; color: theme.textDim; font.pixelSize: 18 }
                        }
                        Rectangle { anchors.fill: parent; radius: 12; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                        Keys.onUpPressed: if (index > 0) recRep.itemAt(index - 1).forceActiveFocus()
                        Keys.onDownPressed: if (index < root.recents.length - 1) recRep.itemAt(index + 1).forceActiveFocus()
                        Keys.onReturnPressed: root.playRequested(modelData.u)
                        Keys.onEnterPressed: root.playRequested(modelData.u)
                    }
                }
            }
        }
        Item { Layout.fillHeight: true }
    }
}