import QtQuick
import QtQuick.Layouts

// Frame 06 · A seguir (queue): current row highlighted (accent-soft + equalizer).
// Mock data until S2; layout/type/tokens follow the frozen baseline.
Item {
    id: root

    readonly property var queue: [
        { t: "Bohemian Rhapsody", m: "Queen · 5:55 · /music/a-night-at-the-opera.flac" },
        { t: "Don't Stop Me Now", m: "Queen · 3:34 · /music/queen-a-night-at-the-opera.flac" },
        { t: "Under Pressure", m: "Queen · 4:08 · /music/queen-a-night-at-the-opera.flac" },
        { t: "Radio Ga Ga", m: "Queen · 5:42 · /music/queen-a-night-at-the-opera.flac" },
        { t: "We Will Rock You", m: "Queen · 2:01 · /music/queen-a-night-at-the-opera.flac" }
    ]

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 48
        spacing: 20

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout { spacing: 6
                Text { text: "REPRODUÇÃO"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
                Text { text: "A seguir"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.displayFont }
                Text { text: "5 itens na fila · tocando agora"; color: theme.textDim; font.pixelSize: 22 }
            }
            Item { Layout.fillWidth: true }
            Rectangle { width: 56; height: 56; radius: 28; color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                Text { anchors.centerIn: parent; text: "⇄"; color: theme.textDim; font.pixelSize: 24 } }
            Rectangle { width: 56; height: 56; radius: 28; color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                Text { anchors.centerIn: parent; text: "⇆"; color: theme.textDim; font.pixelSize: 24 } }
            Rectangle { width: clearT.implicitWidth + 48; height: 56; radius: 28; color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                Text { id: clearT; anchors.centerIn: parent; text: "🗑  Limpar fila"; color: theme.text; font.pixelSize: 22 } }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            focus: true
            keyNavigationEnabled: true
            spacing: 12
            clip: true
            model: root.queue
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 88
                radius: 14
                color: index === 0 ? theme.accentSoft : theme.surface
                focus: true
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 16
                    // equalizer when current, index number otherwise
                    Item {
                        Layout.preferredWidth: 40; Layout.fillHeight: true
                        Row { anchors.verticalCenter: parent.verticalCenter; spacing: 3; visible: index === 0
                            Repeater { model: 4
                                delegate: Rectangle { width: 5; radius: 2; color: theme.accent; height: [12, 20, 10, 16][index] } } }
                        Text { anchors.verticalCenter: parent.verticalCenter; visible: index !== 0; text: index + 1; color: theme.textDim; font.pixelSize: 22 }
                    }
                    Rectangle { width: 56; height: 56; radius: 12; color: theme.surface2
                        Text { anchors.centerIn: parent; text: "♫"; color: theme.textFaint; font.pixelSize: 24 } }
                    ColumnLayout { spacing: 2
                        Text { text: modelData.t; color: index === 0 ? theme.accent : theme.text; font.pixelSize: 24; font.weight: Font.Bold }
                        Text { text: modelData.m; color: theme.textDim; font.pixelSize: 18; elide: Text.ElideRight }
                    }
                    Item { Layout.fillWidth: true }
                }
                Rectangle { anchors.fill: parent; radius: 14; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            }
        }
    }
}