import QtQuick
import QtQuick.Layouts

// Frame 08 · Histórico: list grouped by day with stop position + resume chip.
// Mock data until S2; layout/type/tokens follow the frozen baseline.
Item {
    id: root

    readonly property var rows: [
        { g: true, label: "Hoje" },
        { t: "Interestelar", m: "22:14 · Filmes · parou em 4:10 de 2:49:02", chip: "4:10", c: "3×" },
        { t: "Operações Especiais", m: "21:02 · Séries · assistido até o fim", chip: "", c: "1×" },
        { t: "Duna — Parte Dois", m: "19:45 · Filmes · parou em 1:22:40", chip: "1:22:40", c: "2×" },
        { g: true, label: "Ontem" },
        { t: "Blade Runner 2049", m: "23:10 · Filmes · parou em 0:48:12", chip: "0:48:12", c: "1×" },
        { t: "Cyberpunk: Edgerunners", m: "22:01 · Animes · assistido até o fim", chip: "", c: "5×" },
        { g: true, label: "Segunda-feira, 7 de dezembro" },
        { t: "Alien: Romulus", m: "20:30 · Filmes · parou em 2:01:55", chip: "2:01:55", c: "1×" },
        { t: "Making Of — Duna", m: "19:12 · Bastidores · assistido até o fim", chip: "", c: "1×" }
    ]

    function focusRow(from, dir) {
        var i = from + dir;
        while (i >= 0 && i < root.rows.length) {
            if (!root.rows[i].g) { histRep.itemAt(i).forceActiveFocus(); return; }
            i += dir;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 48
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout { spacing: 6
                Text { text: "HISTÓRICO"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
                Text { text: "Assistidos"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.displayFont }
                Text { text: "312 itens, guardados para sempre neste dispositivo"; color: theme.textDim; font.pixelSize: 22 }
            }
            Item { Layout.fillWidth: true }
            Rectangle { width: 320; height: 56; radius: 28; color: theme.surface; border.width: 1; border.color: theme.strokeStrong
                RowLayout { anchors.fill: parent; anchors.margins: 16; spacing: 8
                    Text { text: "⌕"; color: theme.textDim; font.pixelSize: 22 }
                    Text { text: "Buscar no histórico"; color: theme.textFaint; font.pixelSize: 20 } } }
            Rectangle { width: clearT.implicitWidth + 48; height: 56; radius: 28; color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                Text { id: clearT; anchors.centerIn: parent; text: "🗑  Limpar histórico"; color: theme.text; font.pixelSize: 22 } }
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: col.implicitHeight
            clip: true
            ColumnLayout {
                id: col
                width: parent.width
                spacing: 8
                Repeater {
                    id: histRep
                    model: root.rows
                    delegate: Loader {
                        required property int index
                        required property var modelData
                        Layout.fillWidth: true
                        sourceComponent: modelData.g ? groupComp : rowComp
                        property var data: modelData
                        property int idx: index
                    }
                }
            }
        }
    }

    Component {
        id: groupComp
        Text { text: data.label; color: theme.text; font.pixelSize: 28; font.weight: Font.Bold; font.family: theme.displayFont; topPadding: 12 }
    }
    Component {
        id: rowComp
        Rectangle {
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
                    Text { text: data.t; color: theme.text; font.pixelSize: 22; font.weight: Font.Bold }
                    Text { text: data.m; color: theme.textDim; font.pixelSize: 18 }
                }
                Item { Layout.fillWidth: true }
                Rectangle { visible: data.chip !== ""; width: chipT.implicitWidth + 24; height: 32; radius: 16; color: theme.accentSoft
                    Text { id: chipT; anchors.centerIn: parent; text: data.chip; color: theme.accent; font.pixelSize: 18; font.weight: Font.Bold } }
                Text { text: data.c; color: theme.textDim; font.pixelSize: 18 }
            }
            Rectangle { anchors.fill: parent; radius: 12; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
            Keys.onUpPressed: root.focusRow(idx, -1)
            Keys.onDownPressed: root.focusRow(idx, +1)
        }
    }
}