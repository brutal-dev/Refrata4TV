import QtQuick
import QtQuick.Layouts

// Frame 02 · Home (03 documents its focused state). Geometry taken from the frozen Figma
// frame 23:180 (1920x1080 canvas): page margins 80, hero 1760x400 @ (80,140) with 64px
// padding and per-gap spacing 16/27/20/34, art panel 760 wide on the right, shelf cards
// 360x279 (art 360x202 + centered title/meta), film-frame placeholder icon 52 (card) /
// 96 (hero). Mock data until S2 wires library/history.
Item {
    id: root

    signal playRequested(string path)

    // S2: real data — the history shelf drives hero + row; empty library shows the
    // empty state (frame 20 intent) instead of mock cards.
    readonly property var hist: settings.history
    readonly property var heroRow: hist.length > 0 ? hist[0] : null

    function fmt(ms) {
        var s = Math.max(0, Math.floor((ms || 0) / 1000))
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60
        return (h > 0 ? h + ":" + (m < 10 ? "0" + m : m) : "" + m) + ":" + (r < 10 ? "0" + r : r)
    }

    // Film-frame placeholder art from the design (rounded rect + two vertical dividers).
    component FilmArt: Item {
        property int size: 52
        anchors.fill: parent
        Item {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -12   // design sits the icon slightly above center
            width: size
            height: size
            Rectangle { anchors.fill: parent; radius: 8; color: "transparent"; border.width: 2; border.color: theme.textFaint }
            Rectangle { anchors.top: parent.top; anchors.bottom: parent.bottom; x: parent.width / 3 - 1; width: 2; color: theme.textFaint }
            Rectangle { anchors.top: parent.top; anchors.bottom: parent.bottom; x: 2 * parent.width / 3 - 1; width: 2; color: theme.textFaint }
        }
    }

    component MediaCard: Rectangle {
        property string title
        property string meta
        property string dur
        property real prog
        width: 360
        height: 279
        color: "transparent"
        focus: true
        scale: activeFocus ? 1.03 : 1.0
        Behavior on scale { NumberAnimation { duration: 90 } }

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            Rectangle {   // art 360x202 (16:9)
                Layout.fillWidth: true
                Layout.preferredHeight: 202
                radius: 12
                color: theme.surface2
                clip: true
                FilmArt { size: 52 }
                Rectangle {   // darker glass band at the art bottom (design y=126 h=76)
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 76
                    color: theme.bg
                }
                Rectangle {   // duration chip, bottom-right
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.rightMargin: 12
                    anchors.bottomMargin: 22
                    width: durT.implicitWidth + 24
                    height: 24
                    radius: 6
                    color: theme.glassStrong
                    Text { id: durT; anchors.centerIn: parent; text: dur; color: theme.text; font.pixelSize: 18 }
                }
                Rectangle {   // progress track, inset 12, h=5
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    anchors.bottomMargin: 9
                    height: 5
                    radius: 2
                    color: theme.strokeStrong
                    Rectangle { anchors.left: parent.left; anchors.bottom: parent.bottom; height: 5; radius: 2; width: parent.width * prog; color: theme.accent }
                }
            }
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: title
                color: theme.text
                font.pixelSize: 24
                font.weight: Font.Bold
            }
            Text {
                Layout.fillWidth: true
                Layout.topMargin: -8   // design gap title->meta is 4, spacing is 12
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: meta
                color: theme.textDim
                font.pixelSize: 20
            }
        }
        Rectangle { anchors.fill: parent; radius: 12; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 80
        anchors.rightMargin: 80
        anchors.topMargin: 140   // canvas y: design hero @(80,140) — the frozen frame includes the 96px top bar
        spacing: 0

        // ---- hero (design 23:207: 1760x400, padding 64, gaps 16/27/20/34) ----
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 400
            radius: 24
            color: theme.surface
            clip: true

            Rectangle {   // art panel, right 760px
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 760
                color: theme.surface2
                FilmArt { size: 96 }
            }

            ColumnLayout {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.leftMargin: 64
                anchors.topMargin: 64
                anchors.rightMargin: 24
                spacing: 16

                Text { text: "CONTINUE ASSISTINDO"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
                Text { Layout.fillWidth: true; elide: Text.ElideRight; text: heroRow ? heroRow.title : "Nada por aqui ainda"; color: theme.text; font.pixelSize: 64; font.weight: Font.Light; font.family: theme.tvDisplayFont }
                Text { Layout.fillWidth: true; elide: Text.ElideRight; Layout.topMargin: 11; text: heroRow ? "Faltam " + fmt(heroRow.len - heroRow.pos) : "Reproduza algo e ele aparece aqui para continuar"; color: theme.textDim; font.pixelSize: 20 }
                Rectangle {
                    Layout.topMargin: 4
                    width: 480
                    height: 6
                    radius: 3
                    color: theme.strokeStrong
                    Rectangle { anchors.left: parent.left; height: 6; radius: 3;
                                width: heroRow && heroRow.len > 0 ? 480 * heroRow.pos / heroRow.len : 0; color: theme.accent }
                }
                Rectangle {
                    id: cta
                    Layout.topMargin: 18
                    width: 163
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
                    Keys.onReturnPressed: root.playRequested(heroRow ? heroRow.path : "")
                    Keys.onEnterPressed: root.playRequested(heroRow ? heroRow.path : "")
                }
            }
        }

        Item { Layout.preferredHeight: 56 }   // hero -> shelf title

        RowLayout {
            Layout.fillWidth: true
            Text { text: "Reproduzidos recentemente"; color: theme.text; font.pixelSize: 32; font.weight: Font.Bold; font.family: theme.tvDisplayFont }
            Item { Layout.fillWidth: true }
            Text { text: "Ver tudo  →"; color: theme.textDim; font.pixelSize: 20 }
        }

        Item { Layout.preferredHeight: 25 }   // shelf title -> cards

        RowLayout {
            spacing: 32
            Repeater {
                id: shelfRep
                model: root.hist
                delegate: MediaCard {
                    title: modelData.title
                    meta: modelData.done ? "Assistido até o fim"
                                         : "Parou em " + root.fmt(modelData.pos) + " de " + root.fmt(modelData.len)
                    dur: root.fmt(modelData.len)
                    prog: (modelData.len > 0 && !modelData.done) ? modelData.pos / modelData.len : 0
                    Keys.onLeftPressed: if (index > 0) shelfRep.itemAt(index - 1).forceActiveFocus()
                    Keys.onRightPressed: if (index < root.hist.length - 1) shelfRep.itemAt(index + 1).forceActiveFocus()
                    Keys.onReturnPressed: root.playRequested(modelData.path)
                    Keys.onEnterPressed: root.playRequested(modelData.path)
                }
            }
            Text {
                visible: root.hist.length === 0
                Layout.fillWidth: true
                text: "Biblioteca vazia — adicione pastas em Ajustes e reproduza algo; o histórico aparece aqui."
                color: theme.textDim
                font.pixelSize: 22
            }
        }

        Item { Layout.fillHeight: true }
    }
}