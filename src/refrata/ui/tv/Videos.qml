import QtQuick

// Frame 04 · Vídeos (9:2), geometry node by node from the frozen frame:
// header BIBLIOTECA/Vídeos/sub at 150/186/262; controls row y=316 — sort segment @(80,316) 533x52
// (active pill 131x40 @(12,6), 18px icon+label groups, hit rects 56px tall per 183:612-615),
// Reproduzir tudo 217x56 @(637,316), Adicionar pasta 213x56 @(878,316), view toggle 56x56 @(1115,316);
// 4x2 card grid @(80,420) step 440x320, cards 360x279 (art 360x202 + film icon 52 @(154,62),
// duration pill h24 right @(y156), progress 336x5 @(12,188), title 24 @(214), meta 20 @(247));
// hint @(80,1040) 16px. Icons are the frame's own vectors (assets/). Text sizes calibrated from
// node heights (h24->20px, h29->24px, h22->18px, h19->16px, Inter).
Item {
    id: root

    signal playRequested(string path)
    signal playListRequested(var paths, int idx)

    // S2: real library (MediaFilter proxy); empty folder set shows the empty state.
    readonly property var vids: (typeof library !== "undefined" && library !== null) ? library.videoModel : []
    readonly property var sorts: ["Recentes", "Nome", "Duração", "Tamanho"]
    property int sortIndex: 0

    // design offsets of the four sort groups inside the 533x52 segment (43:298/302, 43:304/306,
    // 43:308/311, 43:313/316) and their 56px hit rects (183:612-615, container-relative)
    readonly property var sortIcon: ["assets/sort-recentes.svg", "assets/sort-nome.svg",
                                     "assets/sort-duracao.svg", "assets/sort-tamanho.svg"]
    readonly property var sortHit: [[38, -2, 105, 56], [177, -2, 75, 56], [286, -2, 97, 56], [417, -2, 104, 56]]

    // W-FIX-1 (2026-12-22): focus entry point — first sort chip (top-left control row).
    function focusFirst() { var it = sortRep.itemAt(0); if (it) it.forceActiveFocus(); }

    function fmt(ms) {
        var s = Math.max(0, Math.floor((ms || 0) / 1000))
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60
        return (h > 0 ? h + ":" + (m < 10 ? "0" + m : m) : "" + m) + ":" + (r < 10 ? "0" + r : r)
    }
    function fmtSize(b) {
        if (!b) return ""
        return b >= 1e9 ? (b / 1e9).toFixed(1) + " GB" : (b / 1e6).toFixed(0) + " MB"
    }

    component VideoCard: Item {
        property string title
        property string meta
        property string dur
        property real prog
        property string thumbPath
        width: 360
        height: 279
        focus: true
        scale: activeFocus ? 1.03 : 1.0
        Behavior on scale { NumberAnimation { duration: 90 } }

        Rectangle {   // art 360x202 (44:296)
            width: 360; height: 202
            radius: 12
            color: theme.surface2
            clip: true
            Image { anchors.fill: parent; source: thumbPath; fillMode: Image.PreserveAspectCrop; visible: thumbPath !== "" }
            Rectangle {   // legibility gradient over real thumbs (44:300 @(0,126) 360x76)
                anchors.fill: parent
                visible: thumbPath !== ""
                gradient: Gradient {
                    GradientStop { position: 0.62; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.55) }
                }
            }
            Image {   // film-frame placeholder 52 @(154,62) (44:297)
                x: 154; y: 62
                width: 52; height: 52
                source: "assets/filmframe.svg"
                visible: thumbPath === ""
            }
            Rectangle {   // duration pill, right edge 12px in (44:302 @(259,156) h24)
                height: 24
                width: dt.implicitWidth + 24
                x: 360 - 12 - width
                y: 156
                radius: 6
                color: theme.glassStrong
                Text { id: dt; anchors.centerIn: parent; text: dur; color: theme.text; font.pixelSize: 18 }
            }
            Rectangle {   // progress track 336x5 @(12,188) (44:304)
                x: 12; y: 188
                width: 336; height: 5
                radius: 2.5
                color: theme.strokeStrong
                Rectangle { anchors.left: parent.left; height: 5; radius: 2.5; width: parent.width * prog; color: theme.accent }
            }
        }
        Text {   // title centered @(0,214) h29 -> 24px Bold (44:306)
            y: 214
            width: 360
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: title
            color: theme.text
            font.pixelSize: 24
            font.weight: Font.Bold
        }
        Text {   // meta centered @(0,247) h24 -> 20px (44:307)
            y: 247
            width: 360
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: meta
            color: theme.textDim
            font.pixelSize: 20
        }
        Rectangle { anchors.fill: parent; anchors.margins: -6; radius: 16; color: "transparent"
                    border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
    }

    // ---- header (9:25/26/27) ----
    Text { x: 80; y: 150; text: "BIBLIOTECA"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
    Text { x: 80; y: 186; text: "Vídeos"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.tvDisplayFont }
    Text {
        x: 80; y: 262
        text: (typeof library !== "undefined" && library !== null)
              ? library.videoCount + (library.videoCount === 1 ? " vídeo" : " vídeos")
                + (library.scanning ? " · escaneando…" : "")
              : "Sem biblioteca"
        color: theme.textDim; font.pixelSize: 20
    }

    // ---- sort segment (43:295 @(80,316) 533x52; active pill 43:297 @(12,6) 131x40 under group 0) ----
    Item {
        id: sortBar
        x: 80; y: 316
        width: 533; height: 52
        Repeater {
            id: sortRep
            model: root.sorts
            delegate: Item {
                required property int index
                required property var modelData
                objectName: "sort-" + index   // focus identity (regression anchor)
                x: index === 0 ? 24 : (index === 1 ? 163 : (index === 2 ? 272 : 403))
                y: 15
                width: 140; height: 22
                // active pill behind the group (design: 12px left pad, 24px total around icon+label)
                Rectangle {
                    x: -12; y: -9
                    width: 50 + lbl.implicitWidth
                    height: 40
                    radius: 20
                    color: theme.surface2
                    visible: root.sortIndex === index
                }
                Image { x: 0; y: 2; width: 18; height: 18; source: root.sortIcon[index] }
                Text { id: lbl; x: 26; y: 0; text: modelData; font.pixelSize: 18
                       color: theme.text }
                // 56px-tall D-pad hit rect (183:612-615), container-relative offsets
                MouseArea {
                    width: root.sortHit[index][2]; height: root.sortHit[index][3]
                    x: root.sortHit[index][0] - (index === 0 ? 24 : (index === 1 ? 163 : (index === 2 ? 272 : 403)))
                    y: root.sortHit[index][1] - 15
                    onClicked: { root.sortIndex = index; parent.forceActiveFocus() }
                }
                focus: true
                Keys.onLeftPressed: if (index > 0) sortRep.itemAt(index - 1).forceActiveFocus()
                Keys.onRightPressed: if (index < root.sorts.length - 1) sortRep.itemAt(index + 1).forceActiveFocus()
                Keys.onDownPressed: grid.forceActiveFocus()
                Keys.onReturnPressed: root.sortIndex = index
                Keys.onEnterPressed: root.sortIndex = index
            }
        }
    }

    // ---- Reproduzir tudo (42:326 @(637,316) 217x56) / Adicionar pasta (42:331 @(878,316) 213x56) ----
    Rectangle {
        id: playAll
        x: 637; y: 316
        width: 217; height: 56
        radius: 28
        color: theme.accent
        focus: true
        Image { x: 24; y: 18; width: 20; height: 20; source: "assets/play.svg" }
        Text { x: 54; y: 17; text: "Reproduzir tudo"; color: theme.onAccent; font.pixelSize: 18; font.weight: Font.Light }
        Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.text }
        Keys.onReturnPressed: root.playListRequested((typeof library !== "undefined" && library !== null) ? library.paths("video") : [], 0)
        Keys.onEnterPressed: root.playListRequested((typeof library !== "undefined" && library !== null) ? library.paths("video") : [], 0)
        Keys.onDownPressed: grid.forceActiveFocus()
    }
    Rectangle {
        id: addFolder
        x: 878; y: 316
        width: 213; height: 56
        radius: 28
        color: "transparent"
        border.width: 1
        border.color: theme.strokeStrong
        focus: true
        Image { x: 24; y: 18; width: 20; height: 20; source: "assets/plus.svg" }
        Text { x: 54; y: 17; text: "Adicionar pasta"; color: theme.text; font.pixelSize: 18 }
        Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
    }
    // view toggle (9:38 @(1115,316) 56x56, icon 24 @(16,16))
    Rectangle {
        id: viewBtn
        x: 1115; y: 316
        width: 56; height: 56
        radius: 28
        color: theme.surface2
        focus: true
        Image { x: 16; y: 16; width: 24; height: 24; source: "assets/view-toggle.svg" }
        Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
    }

    // ---- card grid (44:295..44:386: x 80/520/960/1400, y 420/740) ----
    GridView {
        id: grid
        x: 80; y: 420
        width: 1760; height: 600
        cellWidth: 440; cellHeight: 320
        model: root.vids
        clip: true
        focus: true
        keyNavigationEnabled: true
        Keys.onUpPressed: sortRep.itemAt(0).forceActiveFocus()
        delegate: VideoCard {
            objectName: "vid-card-" + index   // focus identity (regression anchor)
            title: model.title
            meta: (model.folder ? model.folder + " · " : "") + (model.ext || "").toUpperCase() + (model.size ? "  ·  " + root.fmtSize(model.size) : "")
            dur: root.fmt(model.duration)
            prog: 0
            thumbPath: model.thumb || ""
            Keys.onReturnPressed: root.playRequested(model.path)
            Keys.onEnterPressed: root.playRequested(model.path)
        }
    }

    // ---- hint (9:135 @(80,1040) h19 -> 16px) ----
    Text {
        x: 80; y: 1040
        text: "Grade com foco D-pad; ordenação via Menu do controle."
        color: theme.textDim; font.pixelSize: 16
    }
}