import QtQuick
import QtQuick.Layouts

// Frame 08 · Histórico: real data — settings.historyAll (HistoryPageModel, paged from the
// SQLite store, newest first). Resume chip + play count per row; Enter resumes the file.
Item {
    id: root

    signal playRequested(string path)

    function fmt(ms) {
        var s = Math.max(0, Math.floor((ms || 0) / 1000))
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60
        return (h > 0 ? h + ":" + (m < 10 ? "0" + m : m) : "" + m) + ":" + (r < 10 ? "0" + r : r)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 48
        anchors.topMargin: 144   // 96 top bar (part of the frozen frame) + 48 margin
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout { spacing: 6
                Text { text: "HISTÓRICO"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
                Text { text: "Assistidos"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.tvDisplayFont }
                Text { text: "guardado neste dispositivo"; color: theme.textDim; font.pixelSize: 22 }
            }
            Item { Layout.fillWidth: true }
            Rectangle { width: 320; height: 56; radius: 28; color: theme.surface; border.width: 1; border.color: theme.strokeStrong
                RowLayout { anchors.fill: parent; anchors.margins: 16; spacing: 8
                    Text { text: "⌕"; color: theme.textDim; font.pixelSize: 22 }
                    Text { text: "Buscar no histórico"; color: theme.textFaint; font.pixelSize: 20 } } }
            Rectangle { width: clearT.implicitWidth + 48; height: 56; radius: 28; color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                Text { id: clearT; anchors.centerIn: parent; text: "🗑  Limpar histórico"; color: theme.text; font.pixelSize: 22 } }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            focus: true
            keyNavigationEnabled: true
            spacing: 8
            clip: true
            model: settings.historyAll
            delegate: Rectangle {
                width: ListView.view.width
                height: 72
                radius: 12
                color: theme.surface
                focus: true
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 14
                    Rectangle { width: 48; height: 48; radius: 10; color: theme.surface2
                        Text { anchors.centerIn: parent; text: "🎞"; color: theme.textFaint; font.pixelSize: 20 } }
                    ColumnLayout { spacing: 2
                        Text { text: modelData.title; color: theme.text; font.pixelSize: 22; font.weight: Font.Bold }
                        Text {
                            text: modelData.done ? "assistido até o fim"
                                                 : "parou em " + root.fmt(modelData.pos) + " de " + root.fmt(modelData.len)
                            color: theme.textDim; font.pixelSize: 18
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle { visible: !modelData.done && modelData.len > 0
                        width: chipT.implicitWidth + 24; height: 32; radius: 16; color: theme.accentSoft
                        Text { id: chipT; anchors.centerIn: parent; text: root.fmt(modelData.pos); color: theme.accent; font.pixelSize: 18; font.weight: Font.Bold } }
                    Text { text: modelData.plays + "×"; color: theme.textDim; font.pixelSize: 18 }
                }
                Rectangle { anchors.fill: parent; radius: 12; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                Keys.onReturnPressed: root.playRequested(modelData.path)
                Keys.onEnterPressed: root.playRequested(modelData.path)
            }
        }

        Text {
            visible: settings.historyAll.rowCount === 0
            Layout.fillWidth: true
            text: "Nada assistido ainda — o histórico guarda posições e contagens neste dispositivo."
            color: theme.textDim
            font.pixelSize: 22
        }
    }
}