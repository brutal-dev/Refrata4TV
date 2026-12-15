import QtQuick
import QtQuick.Layouts

// Frame 05 · Músicas: header + "Ouvindo agora" band + square-cover shelf.
// Mock data until S2; layout/type/tokens follow the frozen baseline.
Item {
    id: root

    readonly property var tracks: [
        { t: "Bohemian Rhapsody", a: "Queen" },
        { t: "Don't Stop Me Now", a: "Queen" },
        { t: "Under Pressure", a: "Queen" },
        { t: "Radio Ga Ga", a: "Queen" },
        { t: "We Will Rock You", a: "Queen" },
        { t: "Somebody to Love", a: "Queen" }
    ]

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 48
        spacing: 24

        ColumnLayout { spacing: 6
            Text { text: "BIBLIOTECA"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
            Text { text: "Músicas"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.displayFont }
            Text { text: "42 faixas · 3 álbuns · 2:48 no total"; color: theme.textDim; font.pixelSize: 22 }
        }

        // ---- now-playing band ----
        Rectangle {
            Layout.fillWidth: true
            height: 120
            radius: 20
            color: theme.surface

            RowLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 20

                Rectangle {
                    width: 80; height: 80; radius: 14; color: theme.surface2
                    Text { anchors.centerIn: parent; text: "♫"; color: theme.textFaint; font.pixelSize: 30 }
                }
                ColumnLayout { spacing: 4
                    Text { text: "OUVINDO AGORA"; color: theme.accent; font.pixelSize: 18; font.weight: Font.Bold; font.letterSpacing: 2 }
                    Text { text: "Bohemian Rhapsody"; color: theme.text; font.pixelSize: 30; font.weight: Font.Bold }
                    Text { text: "Queen · A Night at the Opera · 2 de 5"; color: theme.textDim; font.pixelSize: 20 }
                }
                Item { Layout.fillWidth: true }
                // equalizer bars
                Row { spacing: 4
                    Repeater { model: 4
                        delegate: Rectangle { width: 6; radius: 3; color: theme.accent
                            height: [16, 26, 12, 22][index] } }
                }
                Rectangle { width: 56; height: 56; radius: 28; color: theme.surface2
                    Text { anchors.centerIn: parent; text: "⏮"; color: theme.text; font.pixelSize: 22 } }
                Rectangle { width: 64; height: 64; radius: 32; color: theme.accent
                    Text { anchors.centerIn: parent; text: "⏸"; color: theme.onAccent; font.pixelSize: 26 } }
                Rectangle { width: 56; height: 56; radius: 28; color: theme.surface2
                    Text { anchors.centerIn: parent; text: "⏭"; color: theme.text; font.pixelSize: 22 } }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 12
            Text { text: "Para ouvir"; color: theme.text; font.pixelSize: 32; font.weight: Font.Bold; font.family: theme.displayFont }

            RowLayout {
                spacing: 20
                Repeater {
                    id: coverRep
                    model: root.tracks
                    delegate: Rectangle {
                        required property int index
                        required property var modelData
                        width: 150; height: 150 + 56
                        radius: 14; color: "transparent"; focus: true
                        scale: activeFocus ? 1.03 : 1.0
                        Behavior on scale { NumberAnimation { duration: 90 } }
                        ColumnLayout { anchors.fill: parent; spacing: 8
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 150; radius: 14; color: theme.surface2
                                Text { anchors.centerIn: parent; text: "♫"; color: theme.textFaint; font.pixelSize: 30 }
                            }
                            Text { Layout.fillWidth: true; text: modelData.t; color: theme.text; font.pixelSize: 20; font.weight: Font.Bold; elide: Text.ElideRight }
                            Text { Layout.fillWidth: true; text: modelData.a; color: theme.textDim; font.pixelSize: 18; elide: Text.ElideRight }
                        }
                        Rectangle { anchors.fill: parent; radius: 14; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                        Keys.onLeftPressed: if (index > 0) coverRep.itemAt(index - 1).forceActiveFocus()
                        Keys.onRightPressed: if (index < root.tracks.length - 1) coverRep.itemAt(index + 1).forceActiveFocus()
                    }
                }
            }
        }
        Item { Layout.fillHeight: true }
    }
}