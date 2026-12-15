import QtQuick
import QtQuick.Layouts

// Frame 04 · Vídeos: page header + sort/controls row + 16:9 grid (one card focused).
// Mock data until S2; layout/type/tokens follow the frozen baseline.
Item {
    id: root

    signal playRequested(string path)
    signal playListRequested(var paths, int idx)

    // S2: real library (MediaFilter proxy); empty folder set shows the empty state.
    readonly property var vids: (typeof library !== "undefined" && library !== null) ? library.videoModel : []
    readonly property var sorts: ["Recentes", "Nome", "Duração", "Tamanho"]

    function fmt(ms) {
        var s = Math.max(0, Math.floor((ms || 0) / 1000))
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60
        return (h > 0 ? h + ":" + (m < 10 ? "0" + m : m) : "" + m) + ":" + (r < 10 ? "0" + r : r)
    }
    function fmtSize(b) {
        if (!b) return ""
        return b >= 1e9 ? (b / 1e9).toFixed(1) + " GB" : (b / 1e6).toFixed(0) + " MB"
    }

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
        property string thumbPath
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
                // real thumbnail when the library produced one, else the design film-frame icon
                Image { anchors.fill: parent; source: thumbPath; fillMode: Image.PreserveAspectCrop; visible: thumbPath !== "" }
                Rectangle { anchors.centerIn: parent; width: 52; height: 52; radius: 8; color: "transparent"; border.width: 2; border.color: theme.textFaint; visible: thumbPath === ""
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
        anchors.topMargin: 144   // 96 top bar (part of the frozen frame) + 48 margin
        spacing: 20

        ColumnLayout { spacing: 6
            Text { text: "BIBLIOTECA"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
            Text { text: "Vídeos"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.tvDisplayFont }
            Text {
                text: (typeof library !== "undefined" && library !== null)
                      ? library.videoCount + (library.scanning ? " vídeos · escaneando…" : " vídeos")
                      : "Sem biblioteca"
                color: theme.textDim; font.pixelSize: 22
            }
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
                focus: true
                Text { id: rt; anchors.centerIn: parent; text: "▶  Reproduzir tudo"; color: theme.onAccent; font.pixelSize: 22; font.weight: Font.DemiBold }
                Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.text }
                Keys.onReturnPressed: root.playListRequested((typeof library !== "undefined" && library !== null) ? library.paths("video") : [], 0)
                Keys.onEnterPressed: root.playListRequested((typeof library !== "undefined" && library !== null) ? library.paths("video") : [], 0)
                Keys.onDownPressed: grid.forceActiveFocus()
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
            model: root.vids
            clip: true
            Keys.onUpPressed: sortRep.itemAt(0).forceActiveFocus()
            delegate: VideoCard {
                title: model.title
                meta: (model.ext || "").toUpperCase() + (model.size ? "  ·  " + root.fmtSize(model.size) : "")
                dur: root.fmt(model.duration)
                prog: 0
                thumbPath: model.thumb || ""
                Keys.onReturnPressed: root.playRequested(model.path)
                Keys.onEnterPressed: root.playRequested(model.path)
            }
        }
    }
}