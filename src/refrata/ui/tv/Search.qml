import QtQuick

// Search overlay (W-FIX-4a, frames 22 · Busca = 150:198 and 23 · Busca · sem
// resultados = 151:212). Loaded by TvShell above the screens, under the top bar:
// the top bar stays visible (frozen frames keep it) and the lupa goes accent when
// open. Geometry follows the frozen captures exactly, including the 4px quirk
// between the first group header offset (+44) and the later ones (+40).
Item {
    id: root

    signal playRequested(string path)
    signal closeRequested()

    // Focus identity contract shared with the shell (W-FIX-1): the field opens focused.
    function focusFirst() { queryInput.forceActiveFocus() }

    property string query: ""

    // Accent/case folding mirrors history._fold so "músicas" matches "Músicas".
    function fold(s) {
        var n = (s || "").toString().normalize("NFKD").toLowerCase();
        return n.replace(/[\u0300-\u036f]/g, "");
    }

    function fmtDur(ms) {
        var s = Math.max(0, Math.floor((ms || 0) / 1000));
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60;
        var mm = (h > 0 && m < 10 ? "0" + m : "" + m);
        return (h > 0 ? h + ":" : "") + mm + ":" + (r < 10 ? "0" + r : "" + r);
    }

    function agoLabel(t) {
        var dias = Math.floor((Date.now() / 1000 - (t || 0)) / 86400);
        if (dias <= 0) return "hoje";
        if (dias === 1) return "ontem";
        return "há " + dias + " dias";
    }

    // Flat model: group headers (t="h") interleaved with result rows (t="r"), with the
    // frozen y baked in. Empty query -> empty list (field-only state).
    function buildFlat() {
        var q = fold(query.trim());
        if (!q) return [];
        var vids = [], mucs = [], hist = [];
        // findByTitle, not search: __init__ binds self.search to the MediaFilter proxy.
        if (typeof library !== "undefined" && library && library.findByTitle) {
            var items = library.findByTitle(query);
            for (var i = 0; i < items.length; i++) {
                if (items[i].kind === "audio") mucs.push(items[i]);
                else vids.push(items[i]);
            }
        }
        var h = (typeof settings !== "undefined" && settings && settings.history) ? settings.history : [];
        for (var j = 0; j < h.length; j++) {
            if (fold(h[j].title).indexOf(q) >= 0) hist.push(h[j]);
        }
        var sections = [
            { label: "Vídeos", rows: vids },
            { label: "Músicas", rows: mucs },
            { label: "Histórico", rows: hist }
        ];
        var out = [];
        var y = 244;
        for (var s = 0; s < sections.length; s++) {
            var sec = sections[s];
            if (sec.rows.length === 0) continue;
            out.push({ t: "h", y: y, label: sec.label, count: sec.rows.length });
            y += (s === 0 ? 44 : 40);   // frozen quirk: group 1 rows start +44, later +40
            for (var k = 0; k < sec.rows.length; k++) {
                var it = sec.rows[k];
                var meta = "";
                var right = "";
                if (sec.label === "Histórico") {
                    meta = "Assistido · " + agoLabel(it.time);
                    right = fmtDur(it.len);
                } else if (it.kind === "audio") {
                    meta = [it.artist, it.album].filter(function (x) { return x; }).join(" · ") || extOf(it.path);
                    right = fmtDur(it.duration);
                } else {
                    meta = [it.folder, extOf(it.path), it.size ? fmtSize(it.size) : ""].filter(function (x) { return x; }).join(" · ");
                    right = fmtDur(it.duration);
                }
                out.push({ t: "r", y: y, path: it.path, title: it.title || extOf(it.path), meta: meta, right: right });
                y += 84;   // row 72 + gap 12
            }
            y += 28;       // section end -> next header (+40)
        }
        return out;
    }

    function extOf(p) {
        var m = /(\.[A-Za-z0-9]+)(?:\?.*)?$/.exec(p || "");
        return m ? m[1].toUpperCase() : "";
    }

    function fmtSize(b) {
        if (!b) return "";
        return (b / 1073741824).toFixed(1) + " GB";
    }

    function firstRow() {
        var f = flatRows;
        for (var i = 0; i < f.length; i++) if (f[i].t === "r") return i;
        return -1;
    }
    function nextRow(i) {
        var f = flatRows;
        for (var n = i + 1; n < f.length; n++) if (f[n].t === "r") return n;
        return -1;
    }
    function prevRow(i) {
        var f = flatRows;
        for (var n = i - 1; n >= 0; n--) if (f[n].t === "r") return n;
        return -1;
    }

    readonly property var flatRows: buildFlat()
    readonly property bool hasQuery: query.trim().length > 0
    readonly property bool hasResults: flatRows.some(function (e) { return e.t === "r"; })
    readonly property real maxY: flatRows.length ? flatRows[flatRows.length - 1].y + 72 : 0

    Component.onCompleted: Qt.callLater(function () { root.focusFirst(); })

    // Opaque body: hides the screen underneath while the top bar (z above) stays visible.
    Rectangle { anchors.fill: parent; color: theme.bg }

    // ---- results list (scrolls under the fixed field) ----
    Flickable {
        id: listFlick
        anchors.fill: parent
        contentHeight: root.maxY + 40
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Repeater {
            id: rowRep
            model: root.flatRows
            delegate: Item {
                required property var modelData
                required property int index
                x: 0
                y: modelData.y

                // ---- group header ----
                Loader {
                    active: modelData.t === "h"
                    sourceComponent: Item {
                        width: 1760
                        height: 29
                        Row {   // label @(80,244) h29; count after it with a 12 gap (150:381/382)
                            id: labelRow
                            x: 80
                            y: 0
                            spacing: 12
                            Text {
                                text: modelData.label
                                color: theme.text; font.pixelSize: 24; font.weight: Font.Bold
                                font.family: theme.tvDisplayFont
                            }
                            Text {
                                y: 5
                                text: modelData.count === 1 ? "1 resultado" : modelData.count + " resultados"
                                color: theme.textDim; font.pixelSize: 20
                            }
                        }
                    }
                }

                // ---- result row (44:383 geometry) ----
                Loader {
                    active: modelData.t === "r"
                    sourceComponent: Rectangle {
                        x: 80
                        width: 1760
                        height: 72
                        radius: 12
                        color: theme.surface
                        focus: true
                        objectName: "res-" + index   // focus identity (regression anchor)

                        Rectangle {   // thumb 48 @(12,12)
                            x: 12; y: 12
                            width: 48; height: 48
                            radius: 8
                            color: theme.surface2
                        }
                        Text {   // titulo @(76,10) h24
                            x: 76; y: 10
                            width: 1560
                            elide: Text.ElideRight
                            text: modelData.title
                            color: theme.text; font.pixelSize: 24; font.weight: Font.DemiBold
                            font.family: theme.tvTextFont
                        }
                        Text {   // meta @(76,40) h19
                            x: 76; y: 40
                            width: 1560
                            elide: Text.ElideRight
                            text: modelData.meta
                            color: theme.textDim; font.pixelSize: 20
                            font.family: theme.tvTextFont
                        }
                        Text {   // direita right-aligned, 24 from the row end (frozen 150:387)
                            anchors.right: parent.right
                            anchors.rightMargin: 24
                            y: 26
                            text: modelData.right
                            color: theme.textDim; font.pixelSize: 20
                            font.family: theme.tvTextFont
                        }
                        Rectangle {   // focus ring (W-FIX-2 family)
                            anchors.fill: parent
                            radius: 12
                            color: "transparent"
                            border.width: parent.activeFocus ? 6 : 0
                            border.color: theme.accent
                        }
                        Keys.onUpPressed: {
                            var p = root.prevRow(index);
                            if (p >= 0) rowRep.itemAt(p).forceActiveFocus();
                            else root.focusFirst();
                        }
                        Keys.onDownPressed: {
                            var n = root.nextRow(index);
                            if (n >= 0) rowRep.itemAt(n).forceActiveFocus();
                        }
                        Keys.onReturnPressed: root.playRequested(modelData.path)
                        Keys.onEnterPressed: root.playRequested(modelData.path)
                    }
                }
            }
        }
    }

    // ---- empty state (frame 23) ----
    Item {
        visible: root.hasQuery && !root.hasResults
        anchors.fill: parent
        Image {   // lupa-grande 64 @(928,340)
            x: 928; y: 340
            width: 64; height: 64
            source: "assets/search-accent.svg"
        }
        Text {   // vazio-titulo @(746.5,460) h34, centered
            y: 460
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Nenhum resultado para \"" + root.query.trim() + "\""
            color: theme.text; font.pixelSize: 28; font.weight: Font.Bold
            font.family: theme.tvDisplayFont
        }
        Text {   // vazio-sub @(668,512) h24, centered
            y: 512
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Tente outro termo ou revise as pastas em Ajustes › Biblioteca."
            color: theme.textDim; font.pixelSize: 20
            font.family: theme.tvTextFont
        }
    }

    // ---- search field (150:377: 1760x64 @(80,140), radius 32) ----
    Rectangle {
        id: fieldBox
        x: 80; y: 140
        width: 1760; height: 64
        radius: 32
        color: theme.surface
        border.width: queryInput.activeFocus ? 2 : 1
        border.color: queryInput.activeFocus ? theme.accent : theme.strokeStrong
        z: 5   // stays above the scrolling list

        Image {   // lupa 18.67 @(24,21), accent (frozen)
            x: 24; y: 21
            width: 18.67; height: 18.67
            source: "assets/search-accent.svg"
        }
        TextInput {   // query text @(64,17) h29 -> 24px
            id: queryInput
            x: 64
            y: 0
            width: parent.width - 64 - 32
            height: parent.height
            verticalAlignment: TextInput.AlignVCenter
            color: theme.text
            selectionColor: theme.accentSoft
            font.pixelSize: 24
            font.family: theme.tvTextFont
            clip: true
            focus: true
            onTextChanged: root.query = text
            Keys.onDownPressed: {
                var f = root.firstRow();
                if (f >= 0) rowRep.itemAt(f).forceActiveFocus();
            }
            Keys.onReturnPressed: {
                var f = root.firstRow();
                if (f >= 0) rowRep.itemAt(f).forceActiveFocus();
            }
            Keys.onEnterPressed: {
                var f = root.firstRow();
                if (f >= 0) rowRep.itemAt(f).forceActiveFocus();
            }
            Keys.onEscapePressed: root.closeRequested()
        }
    }
}
