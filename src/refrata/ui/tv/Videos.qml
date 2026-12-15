import QtQuick
import QtQuick.Layouts

// Frame 04 · Vídeos: page header + sort/controls row + 16:9 grid (one card focused).
// Mock data until S2; layout/type/tokens follow the frozen baseline.
Item {
    id: root

    signal playRequested(int index)

    readonly property var items: [
        { t: "Duna — Parte Dois", m: "Filmes · MKV · 12,4 GB", d: "2:46:31", p: 0.35 },
        { t: "Interestelar", m: "Filmes · MKV · 9,1 GB", d: "2:49:02", p: 0.55 },
        { t: "Blade Runner 2049", m: "Filmes · MKV · 11,7 GB", d: "2:44:08", p: 0.15 },
        { t: "Oppenheimer", m: "Filmes · MP4 · 7,9 GB", d: "3:00:11", p: 0.10 },
        { t: "Operações Especiais", m: "Séries · MP4 · 1,8 GB", d: "43:12", p: 0.80 },
        { t: "Alien: Romulus", m: "Filmes · MKV · 8,4 GB", d: "1:59:12", p: 0.20 },
        { t: "Making Of — Duna", m: "Bastidores · MKV · 2,1 GB", d: "18:44", p: 0.60 },
        { t: "Cyberpunk: Edgerunners", m: "Animes · MP4 · 3,2 GB", d: "24:06", p: 0.45 }
    ]
    readonly property var sorts: ["Recentes", "Nome", "Duração", "Tamanho"]

    component Chip: Rectangle {
        property string label
        property bool active: false
        width: lbl.implicitWidth + 32
        height: 44
        radius: 22
        color: active ? theme.surface2 : "transparent"
        border.width: 1
        border.color: active ? theme.strokeStrong : theme.stroke
        focus: true
        Text { id: lbl; anchors.centerIn: parent; text: label; color: active ? theme.text : theme.textDim; font.pixelSize: 20 }
        Rectangle { anchors.fill: parent; radius: 22; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
    }

    component VideoCard: Rectangle {
        property string title
        property string meta
        property string dur
        property real prog
        width: 250
        height: 141 + 62
        radius: 14
        color: "transparent"
        focus: true
        scale: activeFocus ? 1.03 : 1.0
        Behavior on scale { NumberAnimation { duration: 90 } }
        ColumnLayout {
            anchors.fill: parent
            spacing: 8
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 141
                radius: 12
                color: theme.surface2
                // film-frame placeholder icon (design card art)
                Rectangle { anchors.centerIn: parent; width: 52; height: 52; radius: 8; color: "transparent"; border.width: 2; border.color: theme.textFaint
                    Rectangle { anchors.top: parent.top; anchors.bottom: parent.bottom; x: parent.width / 3 - 1; width: 2; color: theme.textFaint }
                    Rectangle { anchors.top: parent.top; anchors.bottom: parent.bottom; x: 2 * parent.width / 3 - 1; width: 2; color: theme.textFaint }
                }
                Rectangle {
                    anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 8
                    width: dt.implicitWidth + 16; height: 24; radius: 6; color: theme.glassStrong
                    Text { id: dt; anchors.centerIn: parent; text: dur; color: theme.text; font.pixelSize: 16 }
                }
                Rectangle {
                    anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                    height: 4; radius: 2; color: theme.strokeStrong
                    Rectangle { anchors.left: parent.left; height: 4; radius: 2; width: parent.width * prog; color: theme.accent }
                }
            }
            Text { Layout.fillWidth: true; text: title; color: theme.text; font.pixelSize: 22; font.weight: Font.Bold; elide: Text.ElideRight }
            Text { Layout.fillWidth: true; text: meta; color: theme.textDim; font.pixelSize: 18; elide: Text.ElideRight }
        }
        Rectangle { anchors.fill: parent; radius: 14; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 48
        spacing: 20

        ColumnLayout { spacing: 6
            Text { text: "BIBLIOTECA"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
            Text { text: "Vídeos"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.displayFont }
            Text { text: "128 vídeos · atualizado há 2 minutos"; color: theme.textDim; font.pixelSize: 22 }
        }

        RowLayout {
            id: controls
            spacing: 12
            Repeater {
                id: sortRep
                model: root.sorts
                delegate: Chip {
                    label: modelData
                    active: index === 0
                    Keys.onLeftPressed: if (index > 0) sortRep.itemAt(index - 1).forceActiveFocus()
                    Keys.onRightPressed: if (index < root.sorts.length - 1) sortRep.itemAt(index + 1).forceActiveFocus()
                    Keys.onDownPressed: grid.forceActiveFocus()
                }
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                width: rt.implicitWidth + 48; height: 56; radius: 28; color: theme.accent
                Text { id: rt; anchors.centerIn: parent; text: "▶  Reproduzir tudo"; color: theme.onAccent; font.pixelSize: 22; font.weight: Font.DemiBold }
            }
            Rectangle {
                width: at.implicitWidth + 48; height: 56; radius: 28; color: "transparent"; border.width: 1; border.color: theme.strokeStrong
                Text { id: at; anchors.centerIn: parent; text: "+  Adicionar pasta"; color: theme.text; font.pixelSize: 22 }
            }
        }

        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            focus: true
            keyNavigationEnabled: true
            cellWidth: 270
            cellHeight: 215
            model: root.items
            clip: true
            Keys.onUpPressed: sortRep.itemAt(0).forceActiveFocus()
            delegate: VideoCard {
                title: modelData.t
                meta: modelData.m
                dur: modelData.d
                prog: modelData.p
                Keys.onReturnPressed: root.playRequested(index)
                Keys.onEnterPressed: root.playRequested(index)
            }
        }
    }
}