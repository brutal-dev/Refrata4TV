import QtQuick

// Frame 02 · Home (23:180), geometry node by node from the frozen frame:
// hero 1760x400 @(80,140) — art panel 760 wide on the right (23:208/212 + gradients 213/214,
// film icon 96 @(panel+332,140)), CONTINUE ASSISTINDO @(64,64) 20, title @(64,104) 64 Light,
// sub @(64,208) 20, progress 480x6 @(64,252), CTA 163x56 @(64,292) (icon 20 @(24,18), label
// @(54,17) 18); shelf title @(80,596) 32 Bold + "Ver tudo →" @(1620,604) 20; cards 360x279
// @(80,660) step 392 (art 360x202 + film 52 @(154,62), duration pill h24 right @(y156),
// progress 336x5 @(12,188), title 24 @(214), meta 20 @(247)); hint @(80,1010) 16px.
// Real data — settings.history. The mock's hero sub carries category ("Filmes") and the card
// meta carries it too; history rows carry none (data gap).
Item {
    id: root

    signal playRequested(string path)
    // W2 focus order: top bar -> rows. The CTA is the initial focus (frame 02 hint);
    // Up hands focus to the tab row (tabRep.itemAt(0)) via the shell.
    signal tabsFocusRequested()

    // W2: initial focus always visible — frame 02 hint puts it on the hero CTA.
    // focusFirst() is the entry point the shell uses on Down-from-tabs.
    function focusFirst() { cta.forceActiveFocus() }
    Component.onCompleted: cta.forceActiveFocus()

    // S2: real data — the history shelf drives hero + row; empty library shows the
    // empty state (frame 20 intent) instead of mock cards.
    readonly property var hist: settings.history
    readonly property var heroRow: hist.length > 0 ? hist[0] : null

    function fmt(ms) {
        var s = Math.max(0, Math.floor((ms || 0) / 1000))
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60
        return (h > 0 ? h + ":" + (m < 10 ? "0" + m : m) : "" + m) + ":" + (r < 10 ? "0" + r : r)
    }
    function extOf(p) {
        var i = (p || "").lastIndexOf(".")
        return i < 0 ? "" : p.slice(i + 1).toUpperCase()
    }
    function fmtSize(b) {
        if (!b) return ""
        return b >= 1e9 ? (b / 1e9).toFixed(1) + " GB" : (b / 1e6).toFixed(0) + " MB"
    }

    component MediaCard: Item {
        property string title
        property string meta
        property string dur
        property real prog
        width: 360; height: 279
        focus: true
        scale: activeFocus ? 1.03 : 1.0
        Behavior on scale { NumberAnimation { duration: 90 } }

        Rectangle {   // art 360x202 (44:400)
            width: 360; height: 202
            radius: 12
            color: theme.surface2
            clip: true
            Image {   // film-frame placeholder 52 @(154,62) (44:401)
                x: 154; y: 62
                width: 52; height: 52
                source: "assets/filmframe.svg"
            }
            Rectangle {   // legibility gradient over real thumbs (44:404 @(0,126) 360x76)
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.62; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.55) }
                }
            }
            Rectangle {   // duration pill, right edge 12px in (44:406 @(259,156) h24)
                height: 24
                width: dt.implicitWidth + 24
                x: 360 - 12 - width
                y: 156
                radius: 6
                color: theme.glassStrong
                Text { id: dt; anchors.centerIn: parent; text: dur; color: theme.text; font.pixelSize: 18 }
            }
            Rectangle {   // progress track 336x5 @(12,188) (44:408)
                x: 12; y: 188
                width: 336; height: 5
                radius: 2.5
                color: theme.strokeStrong
                Rectangle { anchors.left: parent.left; height: 5; radius: 2.5; width: parent.width * prog; color: theme.accent }
            }
        }
        Text {   // title centered @(0,214) h29 -> 24 Bold (44:410)
            y: 214
            width: 360
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: title
            color: theme.text; font.pixelSize: 24; font.weight: Font.Bold
        }
        Text {   // meta centered @(0,247) h24 -> 20 (44:411)
            y: 247
            width: 360
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: meta
            color: theme.textDim; font.pixelSize: 20
        }
        Rectangle { anchors.fill: parent; anchors.margins: -6; radius: 16; color: "transparent"
                    border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
    }

    // ---- hero (23:207 @(80,140) 1760x400) ----
    Rectangle {
        id: hero
        x: 80; y: 140
        width: 1760; height: 400
        radius: 24
        color: theme.surface
        clip: true

        Rectangle {   // art panel right 760 (23:212) + gradients (23:213/214) + film 96 (23:209)
            x: 1000; y: 0
            width: 760; height: 400
            color: theme.surface2
            Rectangle { anchors.fill: parent
                        gradient: Gradient {
                            GradientStop { position: 0.625; color: "transparent" }
                            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.45) } } }
            Image { x: 332; y: 140; width: 96; height: 96; source: "assets/filmframe.svg" }
        }

        Text { x: 64; y: 64; text: "CONTINUE ASSISTINDO"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
        Text {
            x: 64; y: 104
            width: 900
            elide: Text.ElideRight
            text: heroRow ? heroRow.title : "Nada por aqui ainda"
            color: theme.text; font.pixelSize: 64; font.weight: Font.Light; font.family: theme.tvDisplayFont
        }
        Text {
            x: 64; y: 208
            width: 900
            elide: Text.ElideRight
            text: heroRow
                  ? "Faltam " + root.fmt(Math.max(0, heroRow.len - heroRow.pos)) +
                    (root.extOf(heroRow.path) ? " · " + root.extOf(heroRow.path) : "")
                  : "Reproduza algo e ele aparece aqui para continuar"
            color: theme.textDim; font.pixelSize: 20
        }
        Rectangle {   // progress 480x6 @(64,252) (23:218/219)
            x: 64; y: 252
            width: 480; height: 6
            radius: 3
            color: theme.strokeStrong
            Rectangle { anchors.left: parent.left; height: 6; radius: 3;
                        width: heroRow && heroRow.len > 0 ? 480 * heroRow.pos / heroRow.len : 0; color: theme.accent }
        }
        Rectangle {   // CTA 163x56 @(64,292) (42:299; icon 20 @(24,18), label @(54,17) 18)
            id: cta
            x: 64; y: 292
            width: 163; height: 56
            radius: 28
            color: theme.accent
            focus: true
            objectName: "home-cta"   // DIAG(2026-12-22): focus identity
            onActiveFocusChanged:
                if (typeof diag !== "undefined")
                    diag.noteFocus(activeFocus ? objectName : "");
            scale: activeFocus ? 1.05 : 1.0
            Behavior on scale { NumberAnimation { duration: 90 } }
            Image { x: 24; y: 18; width: 20; height: 20; source: "assets/play.svg" }
            Text { x: 54; y: 17; text: "Continuar"; color: theme.onAccent; font.pixelSize: 18; font.weight: Font.DemiBold }
            Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.text }
            Keys.onDownPressed: {
                // Empty state has no shelf item (frame 20 intent): keep focus on the
                // CTA instead of throwing TypeError on itemAt(0) === null.
                var it = shelfRep.itemAt(0);
                if (it) it.forceActiveFocus();
            }
            Keys.onUpPressed: root.tabsFocusRequested()
            Keys.onReturnPressed: root.playRequested(heroRow ? heroRow.path : "")
            Keys.onEnterPressed: root.playRequested(heroRow ? heroRow.path : "")
        }
    }

    // ---- shelf header (23:222 @(80,596) h39 -> 32 Bold; 23:223 @(1620,604) 20) ----
    Text { x: 80; y: 596; text: "Reproduzidos recentemente"; color: theme.text; font.pixelSize: 32; font.weight: Font.Bold; font.family: theme.tvDisplayFont }
    Text { x: 1620; y: 604; text: "Ver tudo  →"; color: theme.textDim; font.pixelSize: 20 }

    // ---- shelf cards (44:399.. @(80,660) step 392) ----
    Flickable {
        x: 80; y: 660
        width: 1760; height: 279
        contentWidth: shelfRow.width
        contentHeight: height
        clip: true
        Row {
            id: shelfRow
            spacing: 32
            Repeater {
                id: shelfRep
                model: root.hist
                delegate: MediaCard {
                    objectName: "card-" + index   // DIAG(2026-12-22): focus identity
                    onActiveFocusChanged:
                        if (typeof diag !== "undefined")
                            diag.noteFocus(activeFocus ? objectName : "");
                    title: modelData.title
                    meta: {
                        var i = (typeof library !== "undefined" && library) ? library.info(modelData.path) : {}
                        return (i.folder ? i.folder + " · " : "") + root.extOf(modelData.path) +
                               (i.size ? "  ·  " + root.fmtSize(i.size) : "")
                    }
                    dur: root.fmt(modelData.len)
                    prog: (modelData.len > 0 && !modelData.done) ? modelData.pos / modelData.len : 0
                    Keys.onLeftPressed: if (index > 0) shelfRep.itemAt(index - 1).forceActiveFocus()
                    Keys.onRightPressed: if (index < root.hist.length - 1) shelfRep.itemAt(index + 1).forceActiveFocus()
                    Keys.onReturnPressed: root.playRequested(modelData.path)
                    Keys.onEnterPressed: root.playRequested(modelData.path)
                }
            }
        }
    }

    Text {
        visible: root.hist.length === 0
        x: 80; y: 660
        text: "Biblioteca vazia — adicione pastas em Ajustes e reproduza algo; o histórico aparece aqui."
        color: theme.textDim
        font.pixelSize: 20
    }

    // ---- hint (23:272 @(80,1010) h19 -> 16px) ----
    Text {
        x: 80; y: 1010
        text: "Foco inicial da tela: CTA do hero (anel accent + glow). D-pad desce para a prateleira."
        color: theme.textDim; font.pixelSize: 16
    }
}