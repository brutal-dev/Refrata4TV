import QtQuick
import QtQuick.Layouts

// Frame 02 · Home (03 documents its focused state). Hero "Continue watching" + shelf row.
// Mock data until S2 wires library/history; layout/type/tokens follow the frozen baseline.
// Focus ring + scale are the selection feedback; play action lands with S3.
Item {
    id: root

    readonly property var played: [
        { t: "Duna — Parte Dois", m: "Filmes · MKV · 12,4 GB", d: "2:46:31", p: 0.35 },
        { t: "Interestelar", m: "Filmes · MKV · 9,1 GB", d: "2:49:02", p: 0.55 },
        { t: "Operações Especiais", m: "Séries · MP4 · 1,8 GB", d: "43:12", p: 0.80 },
        { t: "Blade Runner 2049", m: "Filmes · MKV · 11,7 GB", d: "2:44:08", p: 0.15 }
    ]

    component ThumbArt: Item {
        // fill the container so the centered placeholder lands in the middle, not at (0,0)
        anchors.fill: parent
        Rectangle {
            anchors.centerIn: parent
            width: 56; height: 40; radius: 6
            color: "transparent"
            border.width: 2
            border.color: theme.textFaint
        }
    }

    component MediaCard: Rectangle {
        property string title
        property string meta
        property string dur
        property real prog
        width: 232
        height: 131 + 62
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
                Layout.preferredHeight: 131
                radius: 12
                color: theme.surface2
                ThumbArt {}
                Rectangle {
                    anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 8
                    width: durT.implicitWidth + 16; height: 24; radius: 6
                    color: theme.glassStrong
                    Text { id: durT; anchors.centerIn: parent; text: dur; color: theme.text; font.pixelSize: 16 }
                }
                Rectangle {
                    anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                    height: 4; radius: 2; color: theme.strokeStrong
                    Rectangle { anchors.left: parent.left; anchors.bottom: parent.bottom; height: 4; radius: 2; width: parent.width * prog; color: theme.accent }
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
        spacing: 28

        // Hero: explicit anchors + fixed sizes (deterministic; nested RowLayout +
        // Layout.margins distributed unpredictably when font metrics were degenerate).
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 300
            radius: 24
            color: theme.surface
            clip: true

            Rectangle {   // art panel, right edge
                id: heroArt
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 400
                color: theme.surface2
                ThumbArt {}
            }

            Column {     // text block, left edge, vertically centered
                anchors.left: parent.left
                anchors.right: heroArt.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 40
                anchors.rightMargin: 24
                spacing: 14

                Text { text: "CONTINUE ASSISTINDO"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
                Text { width: parent.width; elide: Text.ElideRight; text: "Gran Turismo — O Filme"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.displayFont }
                Text { width: parent.width; elide: Text.ElideRight; text: "Faltam 1:02:11  ·  MKV  ·  Filmes"; color: theme.textDim; font.pixelSize: 22 }
                Rectangle {
                    width: 420
                    height: 6; radius: 3; color: theme.strokeStrong
                    Rectangle { anchors.left: parent.left; height: 6; radius: 3; width: parent.width * 0.42; color: theme.accent }
                }
                Rectangle {
                    id: cta
                    width: 260   // fixed: >=56px target, no dependence on text metrics
                    height: 56
                    radius: 28
                    color: theme.accent
                    focus: true
                    scale: activeFocus ? 1.05 : 1.0
                    Behavior on scale { NumberAnimation { duration: 90 } }
                    Row {
                        anchors.centerIn: parent
                        spacing: 10
                        Text { text: "▶"; color: theme.onAccent; font.pixelSize: 20 }
                        Text { text: "Continuar"; color: theme.onAccent; font.pixelSize: 24; font.weight: Font.DemiBold }
                    }
                    Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.text }
                    Keys.onDownPressed: shelfRep.itemAt(0).forceActiveFocus()
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                Text { Layout.fillWidth: true; elide: Text.ElideRight; text: "Reproduzidos recentemente"; color: theme.text; font.pixelSize: 32; font.weight: Font.Bold; font.family: theme.displayFont }
                Item { Layout.preferredWidth: 24 }
                Text { text: "Ver tudo  →"; color: theme.textDim; font.pixelSize: 20 }
            }

            RowLayout {
                spacing: 20
                Repeater {
                    id: shelfRep
                    model: root.played
                    delegate: MediaCard {
                        title: modelData.t
                        meta: modelData.m
                        dur: modelData.d
                        prog: modelData.p
                        Keys.onLeftPressed: if (index > 0) shelfRep.itemAt(index - 1).forceActiveFocus()
                        Keys.onRightPressed: if (index < root.played.length - 1) shelfRep.itemAt(index + 1).forceActiveFocus()
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
    }
}