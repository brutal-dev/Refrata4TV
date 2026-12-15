import QtQuick
import QtQuick.Layouts

// Frame 06 · A seguir (queue): current row highlighted (accent-soft + equalizer).
// Mock data until S2; layout/type/tokens follow the frozen baseline.
Item {
    id: root

    signal playListRequested(var paths, int idx)

    // S2/S3: the player's own queue (engine.queue)
    readonly property var queue: player.queue

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 48
        anchors.topMargin: 144   // 96 top bar (part of the frozen frame) + 48 margin
        spacing: 20

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout { spacing: 6
                Text { text: "REPRODUÇÃO"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
                Text { text: "A seguir"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.tvDisplayFont }
                Text { text: player.queueCount + (player.queueCount === 1 ? " item na fila" : " itens na fila") + (player.hasMedia ? " · tocando agora" : ""); color: theme.textDim; font.pixelSize: 22 }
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
                color: index === player.currentIndex ? theme.accentSoft : theme.surface
                focus: true
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 16
                    // equalizer when current, index number otherwise
                    Item {
                        Layout.preferredWidth: 40; Layout.fillHeight: true
                        Row { anchors.verticalCenter: parent.verticalCenter; spacing: 3; visible: index === player.currentIndex
                            Repeater { model: 4
                                delegate: Rectangle { width: 5; radius: 2; color: theme.accent; height: [12, 20, 10, 16][index] } } }
                        Text { anchors.verticalCenter: parent.verticalCenter; visible: index !== player.currentIndex; text: index + 1; color: theme.textDim; font.pixelSize: 22 }
                    }
                    Rectangle { width: 56; height: 56; radius: 12; color: theme.surface2
                        Text { anchors.centerIn: parent; text: "♫"; color: theme.textFaint; font.pixelSize: 24 } }
                    ColumnLayout { spacing: 2
                        Text { text: modelData.title || modelData.path; color: index === player.currentIndex ? theme.accent : theme.text; font.pixelSize: 24; font.weight: Font.Bold; elide: Text.ElideRight }
                        Text { text: modelData.path; color: theme.textDim; font.pixelSize: 18; elide: Text.ElideRight }
                    }
                    Item { Layout.fillWidth: true }
                }
                Keys.onReturnPressed: root.playListRequested(player.queue.map(function (q) { return q.path }), index)
                Keys.onEnterPressed: root.playListRequested(player.queue.map(function (q) { return q.path }), index)
                Rectangle { anchors.fill: parent; radius: 14; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            }
        }
    }
}