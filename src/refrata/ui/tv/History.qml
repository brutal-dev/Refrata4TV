import QtQuick

// Frame 08 · Histórico (19:240), geometry node by node from the frozen frame:
// header 150/186/262; search box 419x56 @(1180,190) (icon 22 @(20,17), placeholder @(56,16) 20px);
// Limpar histórico 217x56 @(1623,190) (icon 20 @(24,18), label @(54,17) 18px); day sections
// ("Hoje"/"Ontem"/"Segunda-feira, 7 de dezembro") 26px at 288/587/808 with rows 1760x64 step 78
// (thumb 84x47 @(18,8) + film icon 22, title @(130,9) 22 Bold, sub @(130,38) 18, resume chip
// h36 ending x=1640, count @(1660,21.5) 18); hint @(80,1016) 16px. Real data — settings.historyAll
// (HistoryPageModel, paged, role "day" = local YYYY-MM-DD). The mock's per-row category ("Filmes")
// is not in the history rows; omitted until the model exposes it.
Item {
    id: root

    signal playRequested(string path)

    function fmt(ms) {
        var s = Math.max(0, Math.floor((ms || 0) / 1000))
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60
        return (h > 0 ? h + ":" + (m < 10 ? "0" + m : m) : "" + m) + ":" + (r < 10 ? "0" + r : r)
    }
    function hhmm(ts) {
        if (!ts) return ""
        return Qt.formatTime(new Date(ts * 1000), "HH:mm")
    }
    function dayLabel(day) {   // "YYYY-MM-DD" -> "Hoje" / "Ontem" / "Segunda-feira, 7 de dezembro"
        if (!day) return ""
        var d = new Date(day + "T00:00:00")
        var now = new Date()
        var today = new Date(now.getFullYear(), now.getMonth(), now.getDate())
        var diff = Math.round((today - d) / 86400000)
        if (diff === 0) return "Hoje"
        if (diff === 1) return "Ontem"
        var dias = ["Domingo", "Segunda-feira", "Terça-feira", "Quarta-feira", "Quinta-feira",
                    "Sexta-feira", "Sábado"]
        var meses = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto",
                     "setembro", "outubro", "novembro", "dezembro"]
        return dias[d.getDay()] + ", " + d.getDate() + " de " + meses[d.getMonth()]
    }

    // W-FIX-1 (2026-12-22): focus entry point — first history row (its focused inner rect),
    // else the clear button (always present).
    function focusFirst() {
        var row = histList.itemAtIndex(0);
        if (row) {
            for (var i = 0; i < row.children.length; i++) {
                if (row.children[i].focus) { row.children[i].forceActiveFocus(); return; }
            }
        }
        clearBtn.forceActiveFocus();
    }

    // ---- header (19:263/264/265) ----
    Text { x: 80; y: 150; text: "HISTÓRICO"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
    Text { x: 80; y: 186; text: "Assistidos"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.tvDisplayFont }
    Text {
        x: 80; y: 262
        text: (typeof settings !== "undefined" && settings.historyAll)
              ? settings.historyAll.count + " itens, guardados para sempre neste dispositivo"
              : "guardados para sempre neste dispositivo"
        color: theme.textDim; font.pixelSize: 20
    }

    // ---- search box (19:266 @(1180,190) 419x56) ----
    Rectangle {
        x: 1180; y: 190
        width: 419; height: 56
        radius: 28
        color: theme.surface
        border.width: 1
        border.color: theme.strokeStrong
        Image { x: 20; y: 17; width: 22; height: 22; source: "assets/search.svg" }
        Text { x: 56; y: 16; text: "Buscar no histórico"; color: theme.textFaint; font.pixelSize: 20 }
    }

    // ---- clear history (52:116 @(1623,190) 217x56) — double confirm lands with the settings slice ----
    Rectangle {
        id: clearBtn
        objectName: "hist-clear"   // focus identity (regression anchor)
        x: 1623; y: 190
        width: 217; height: 56
        radius: 28
        color: "transparent"
        border.width: 1
        border.color: theme.strokeStrong
        focus: true
        Image { x: 24; y: 18; width: 20; height: 20; source: "assets/trash.svg" }
        Text { x: 54; y: 17; text: "Limpar histórico"; color: theme.text; font.pixelSize: 18 }
        Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
    }

    // ---- day sections + rows (ListView section on role "day") ----
    // The section delegate always carries 20px of top pad, so the list starts 20px above the
    // first section (268) to land "Hoje" at the design y=288.
    ListView {
        id: histList
        x: 80; y: 268
        width: 1760; height: 732
        clip: true
        focus: true
        spacing: 0
        model: settings.historyAll

        section.property: "day"
        section.criteria: ViewSection.FullString   // W-FIX: 6.8 enum has no FirstItem (silent binding failure); FullString = one section per distinct day
        section.delegate: Item {
            width: 1760
            height: 65   // 20 top pad (0 for the first section via the list origin) + 31 label + 14 gap
            Text {
                y: 20
                text: root.dayLabel(section)
                color: theme.text; font.pixelSize: 26; font.weight: Font.Bold
            }
        }

        delegate: Item {
            required property int index
            required property var modelData
            width: 1760; height: 78   // 64 row + 14 gap to the next delegate
            Rectangle {
                objectName: "hist-row"   // focus identity (regression anchor)
                width: 1760; height: 64
                radius: 14
                color: theme.surface
                focus: true
                Rectangle {   // thumb 84x47 @(18,8) (19:272) + film icon 22 (22:231)
                    x: 18; y: 8
                    width: 84; height: 47
                    radius: 10
                    color: theme.surface2
                    Image { anchors.centerIn: parent; width: 22; height: 22; source: "assets/filmframe.svg" }
                }
                Text {   // title @(130,9) h27 -> 22 Bold (19:273)
                    x: 130; y: 9
                    text: modelData.title
                    color: theme.text; font.pixelSize: 22; font.weight: Font.Bold
                }
                Text {   // sub @(130,38) h21 -> 18 (19:274); category = the row's folder name
                    x: 130; y: 38
                    text: {
                        var i = (typeof library !== "undefined" && library) ? library.info(modelData.path) : {}
                        return root.hhmm(modelData.time) + (i.folder ? " · " + i.folder : "") + " · " +
                               (modelData.done ? "assistido até o fim"
                                               : "parou em " + root.fmt(modelData.pos) + " de " + root.fmt(modelData.len))
                    }
                    color: theme.textDim; font.pixelSize: 18
                }
                Rectangle {   // resume chip, ends x=1640 (19:275 @(1575,14) 65x36)
                    visible: !modelData.done && modelData.len > 0
                    height: 36
                    width: chipT.implicitWidth + 32
                    x: 1640 - width
                    y: 14
                    radius: 18
                    color: theme.accentSoft
                    Text { id: chipT; anchors.centerIn: parent; text: root.fmt(modelData.pos); color: theme.accent; font.pixelSize: 16; font.weight: Font.Bold }
                }
                Text {   // count @(1660,21.5) h21 -> 18 (19:277)
                    x: 1660; y: 21.5
                    text: modelData.plays + "×"
                    color: theme.textDim; font.pixelSize: 18
                }
                Rectangle { anchors.fill: parent; radius: 14; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
                Keys.onReturnPressed: root.playRequested(modelData.path)
                Keys.onEnterPressed: root.playRequested(modelData.path)
            }
        }
    }

    Text {
        visible: typeof settings !== "undefined" && settings.historyAll && settings.historyAll.rowCount === 0
        x: 80; y: 333
        text: "Nada assistido ainda — o histórico guarda posições e contagens neste dispositivo."
        color: theme.textDim; font.pixelSize: 20
    }

    // ---- hint (19:316 @(80,1016) h19 -> 16px) ----
    Text {
        x: 80; y: 1016
        text: "Retomar: OK na entrada continua do ponto salvo. Dupla confirmação para limpar tudo."
        color: theme.textDim; font.pixelSize: 16
    }
}