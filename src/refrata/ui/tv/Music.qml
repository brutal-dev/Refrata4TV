import QtQuick
import QtQuick.Layouts

// Frame 05 · Músicas: header + "Ouvindo agora" band + square-cover shelf.
// Mock data until S2; layout/type/tokens follow the frozen baseline.
Item {
    id: root

    signal playRequested(string path)

    // S2: real library (audio filter)
    readonly property var tracks: (typeof library !== "undefined" && library !== null) ? library.musicModel : []

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 48
        anchors.topMargin: 144   // 96 top bar (part of the frozen frame) + 48 margin
        spacing: 24

        ColumnLayout { spacing: 6
            Text { text: "BIBLIOTECA"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
            Text { text: "Músicas"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.tvDisplayFont }
            Text {
                text: (typeof library !== "undefined" && library !== null) ? library.audioCount + " faixas" : "Sem biblioteca"
                color: theme.textDim; font.pixelSize: 22
            }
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
                    Text { text: player.title !== "" ? player.title : "Nada tocando"; color: theme.text; font.pixelSize: 30; font.weight: Font.Bold }
                    Text { text: player.hasMedia ? (player.artist !== "" ? player.artist + (player.album !== "" ? " · " + player.album : "") : "—")
                                                 : "Escolha uma faixa abaixo"; color: theme.textDim; font.pixelSize: 20 }
                }
                Item { Layout.fillWidth: true }
                // equalizer bars
                Row { spacing: 4
                    Repeater { model: 4
                        delegate: Rectangle { width: 6; radius: 3; color: theme.accent
                            height: [16, 26, 12, 22][index] } }
                }
                Rectangle { width: 56; height: 56; radius: 28; color: theme.surface2; focus: true
                    Text { anchors.centerIn: parent; text: "⏮"; color: theme.text; font.pixelSize: 22 }
                    Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                    Keys.onReturnPressed: player.previous()
                    Keys.onEnterPressed: player.previous() }
                Rectangle { width: 64; height: 64; radius: 32; color: theme.accent; focus: true
                    Text { anchors.centerIn: parent; text: player.playing ? "⏸" : "▶"; color: theme.onAccent; font.pixelSize: 26 }
                    Rectangle { anchors.fill: parent; radius: 32; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.text }
                    Keys.onReturnPressed: player.togglePlay()
                    Keys.onEnterPressed: player.togglePlay() }
                Rectangle { width: 56; height: 56; radius: 28; color: theme.surface2; focus: true
                    Text { anchors.centerIn: parent; text: "⏭"; color: theme.text; font.pixelSize: 22 }
                    Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                    Keys.onReturnPressed: player.next()
                    Keys.onEnterPressed: player.next() }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 12
            Text { text: "Para ouvir"; color: theme.text; font.pixelSize: 32; font.weight: Font.Bold; font.family: theme.tvDisplayFont }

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
                                Image { anchors.fill: parent; source: model.thumb || ""; fillMode: Image.PreserveAspectCrop }
                                Text { anchors.centerIn: parent; text: "♫"; color: theme.textFaint; font.pixelSize: 30; visible: !model.thumb }
                            }
                            Text { Layout.fillWidth: true; text: model.title; color: theme.text; font.pixelSize: 20; font.weight: Font.Bold; elide: Text.ElideRight }
                            Text { Layout.fillWidth: true; text: model.artist || ""; color: theme.textDim; font.pixelSize: 18; elide: Text.ElideRight }
                        }
                        Rectangle { anchors.fill: parent; radius: 14; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                        Keys.onLeftPressed: if (index > 0) coverRep.itemAt(index - 1).forceActiveFocus()
                        Keys.onRightPressed: if (index < root.tracks.length - 1) coverRep.itemAt(index + 1).forceActiveFocus()
                        Keys.onReturnPressed: root.playRequested(model.path)
                        Keys.onEnterPressed: root.playRequested(model.path)
                    }
                }
            }
        }
        Item { Layout.fillHeight: true }
    }
}