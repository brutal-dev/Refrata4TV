import QtQuick
import QtQuick.Controls

// Ajustes (W-FIX-4b, frames 09â€“15 = 12:228/71:114/71:198/71:293/71:389/71:476/71:562).
// Frozen skeleton: eyebrow @(80,150) 20 accent ls2, title @(80,186) 56, sub @(80,262) 20,
// tab pills @(80,306) h72 gap 12 (icon 24 @(center,10), label 18 @(center,42)),
// cards y400 (left x80 w1150, right x1280 w560, gap 30, r32, surface),
// card title @(36,28) 24 DemiBold, rows start y96, pitch 90, controls right edge = cardW-70.
// Micro-quirks of the frozen frames (codec inline desc, sobre pitch 50) are normalized to a
// maintainable row model; see build/wfix4b_geometry.json "deviations".
// Policy (user-approved 2026-12-23): rows without a TV backend render frozen with a dimmed
// (opacity 0.4) non-focusable control + helper "IndisponÃ­vel nesta versÃ£o"; wired rows
// (resume, hwdec, accent swatches) are live.
Item {
    id: root

    // UP on a tab pill hands focus back to the top bar (last tab); the shell wires this
    // in screenLoader.onLoaded. Without it the top bar is unreachable from Ajustes.
    signal topBarFocusRequested()

    property string tab: "geral"

    readonly property var tabs: [
        { key: "geral", label: "Geral", icon: "assets/set-home.svg" },
        { key: "reproducao", label: "ReproduÃ§Ã£o", icon: "assets/play.svg" },
        { key: "som", label: "Som", icon: "assets/volume.svg" },
        { key: "legendas", label: "Legendas", icon: "assets/set-subs.svg" },
        { key: "biblioteca", label: "Biblioteca", icon: "assets/set-folder.svg" },
        { key: "sistema", label: "Sistema", icon: "assets/set-sliders.svg" },
        { key: "sobre", label: "Sobre", icon: "assets/set-info.svg" }
    ]

    readonly property var accents: [
        "#FF7A2F", "#FF5A5F", "#3E91FF", "#6C63FF", "#22C3A6", "#E8A33D", "#F25C9A", "#8E8E93"
    ]

    // ---- focus registry (W-FIX-1 contract): pills + enabled rows, per column ----
    property var pills: []
    property var rowsLeft: []
    property var rowsRight: []

    function colList(col) { return col === "left" ? rowsLeft : rowsRight; }

    function focusFirst() {
        var i = tabKeyIndex(tab);
        if (pills.length && i >= 0 && pills[i]) pills[i].forceActiveFocus();
    }

    function tabKeyIndex(k) {
        for (var i = 0; i < tabs.length; i++) if (tabs[i].key === k) return i;
        return -1;
    }

    function navRow(col, from, dir) {
        var list = colList(col);
        for (var n = from + dir; n >= 0 && n < list.length; n += dir)
            if (list[n].enabled) return list[n].item;
        return null;
    }

    function firstEnabledRow(col) {
        var list = colList(col);
        for (var i = 0; i < list.length; i++) if (list[i].enabled) return list[i].item;
        return null;
    }

    onTabChanged: { rowsLeft = []; rowsRight = []; }

    Component.onCompleted: Qt.callLater(function () { root.focusFirst(); });

    // ---------------------------------------------------------------- header
    Text {
        x: 80; y: 150
        text: "PREFERÃŠNCIAS"
        color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2
        font.family: theme.tvTextFont
    }
    Text {
        x: 80; y: 186
        text: root.tabData().title
        color: theme.text; font.pixelSize: 56; font.weight: Font.Light
        font.family: theme.tvDisplayFont
    }
    Text {
        x: 80; y: 262
        text: root.tabData().sub
        color: theme.textDim; font.pixelSize: 20
        font.family: theme.tvTextFont
    }

    // ---------------------------------------------------------------- tabs
    Row {
        id: tabRow
        x: 80; y: 306
        spacing: 12

        Repeater {
            model: root.tabs
            delegate: Rectangle {
                required property var modelData
                required property int index
                height: 72
                width: tabLabel.implicitWidth + 48
                radius: 16
                color: root.tab === modelData.key ? theme.accent : theme.surface2
                focus: true
                objectName: "set-tab-" + modelData.key

                Image {   // icon 24 @(center,10); dim on inactive pills
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 10
                    width: 24; height: 24
                    opacity: root.tab === modelData.key ? 1 : 0.62
                    source: modelData.icon
                }
                Text {
                    id: tabLabel
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 42
                    text: modelData.label
                    color: root.tab === modelData.key ? theme.text : theme.textDim
                    font.pixelSize: 18; font.weight: Font.DemiBold
                    font.family: theme.tvTextFont
                }
                Rectangle {   // focus ring (W-FIX-2 family)
                    anchors.fill: parent
                    radius: 16
                    color: "transparent"
                    border.width: parent.activeFocus ? 6 : 0
                    border.color: theme.accent
                }
                Keys.onLeftPressed: {
                    var p = root.pills[index - 1];
                    if (p) p.forceActiveFocus();
                }
                Keys.onRightPressed: {
                    var n = root.pills[index + 1];
                    if (n) n.forceActiveFocus();
                }
                Keys.onDownPressed: {
                    var r = root.firstEnabledRow("left");
                    if (r) r.forceActiveFocus();
                }
                Keys.onUpPressed: root.topBarFocusRequested()
                Keys.onReturnPressed: root.tab = modelData.key
                Keys.onEnterPressed: root.tab = modelData.key
                Component.onCompleted: root.pills[index] = this
            }
        }
    }

    // ---------------------------------------------------------------- columns
    Column {
        id: colLeft
        x: 80; y: 400
        width: 1150
        spacing: 30
        Repeater {
            model: root.tabData().left
            delegate: Loader {
                required property var modelData
                property string col: "left"
                width: 1150
                sourceComponent: modelData.static ? brandCard : cardBox
                onLoaded: if (item && item.col !== undefined) item.col = col
            }
        }
    }
    Column {
        id: colRight
        x: 1280; y: 400
        width: 560
        spacing: 30
        Repeater {
            model: root.tabData().right
            delegate: Loader {
                required property var modelData
                property string col: "right"
                width: 560
                sourceComponent: modelData.static ? brandCard : cardBox
                onLoaded: if (item && item.col !== undefined) item.col = col
            }
        }
    }

    // ---------------------------------------------------------------- cards
    Component {
        id: cardBox
        Rectangle {
            id: cardRoot
            property string col: "left"   // assigned by the column Loader (onLoaded)
            width: col === "left" ? 1150 : 560
            height: topBlock + rowsCol.height + 34
            readonly property real topBlock: modelData.staticTop ? 250 : 96
            radius: 32
            color: theme.surface

            Text {   // card title @(36,28) 24 DemiBold
                x: 36; y: 28
                text: modelData.card
                color: theme.text; font.pixelSize: 24; font.weight: Font.DemiBold
                font.family: theme.tvDisplayFont
                visible: !modelData.staticTop
            }
            Image {   // sobre card: brand mark centered
                visible: !!modelData.staticTop
                anchors.horizontalCenter: parent.horizontalCenter
                y: 60
                width: 48; height: 48
                source: "assets/brand-monitor.svg"
            }
            Text {
                visible: !!modelData.staticTop
                y: 160
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Refrata4TV"
                color: theme.text; font.pixelSize: 34; font.weight: Font.DemiBold
                font.family: theme.tvDisplayFont
            }
            Text {
                visible: !!modelData.staticTop
                y: 204
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "AdaptaÃ§Ã£o Android TV"
                color: theme.textDim; font.pixelSize: 22
            }
            Column {
                id: rowsCol
                x: 36
                y: topBlock
                width: parent.width - 72
                spacing: modelData.spacing !== undefined ? modelData.spacing : 28
                Repeater {
                    model: modelData.rows || []
                    delegate: SettingRow {
                        row: modelData
                        col: cardRoot.col
                    }
                }
            }
        }
    }

    // ---- brand card (frame 09 right column, static) ----
    Component {
        id: brandCard
        Rectangle {
            width: 560
            height: 400
            radius: 32
            color: theme.surface
            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 95
                width: 48; height: 48
                source: "assets/brand-monitor.svg"
            }
            Text {
                y: 160
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Refrata4TV"
                color: theme.text; font.pixelSize: 31; font.weight: Font.DemiBold
                font.family: theme.tvDisplayFont
            }
            Text {
                y: 200
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "AdaptaÃ§Ã£o Android TV"
                color: theme.textDim; font.pixelSize: 22
            }
            Repeater {
                model: [
                    "Baseado em Refrata v2.2.1",
                    "GPL-3.0 Â· Â© LucsLabs Studios",
                    "Projeto fork independente.",
                    "\"VLC\" Ã© marca da VideoLAN."
                ]
                delegate: Text {
                    required property var modelData
                    required property int index
                    y: [250, 278, 306, 350][index]
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: theme.textFaint; font.pixelSize: 19
                }
            }
        }
    }

    // ---------------------------------------------------------------- row
    component SettingRow: Item {
        property var row
        property string col: "left"
        property bool enabled: row ? row.enabled === true : false
            readonly property real rh: !enabled ? 90
                : (row.ctrl === "swatches" && root.tab === "geral") ? 114
                : 64
            width: parent.width
            height: rh
            focus: enabled
            objectName: "set-row-" + row.key

            Text {   // row title (22 DemiBold)
                id: titleText
                x: 0; y: 0
                text: row.title
                color: enabled ? theme.text : theme.textDim
                font.pixelSize: 22; font.weight: Font.DemiBold
                font.family: theme.tvTextFont
            }
            Text {   // row desc (18) â€” below title, or inline when descInline
                x: row.descInline ? titleText.x + titleText.width + 16 : 0
                y: row.descInline ? 2 : 28
                text: row.descInline || row.desc || ""
                visible: text !== ""
                color: enabled ? theme.textDim : theme.textFaint
                font.pixelSize: 18
                font.family: theme.tvTextFont
            }
            Text {   // helper for rows without backend (user-approved 2026-12-23)
                visible: !enabled
                x: 0; y: 56
                text: "IndisponÃ­vel nesta versÃ£o"
                color: theme.textFaint; font.pixelSize: 18; font.styleName: "Italic"
                font.family: theme.tvTextFont
            }
            Rectangle {   // focus ring (W-FIX-2 family)
                anchors.fill: parent
                radius: 16
                color: "transparent"
                border.width: parent.activeFocus ? 6 : 0
                border.color: theme.accent
            }

            // Controls stacked inline (component declarations receive `row` explicitly;
            // a Component object would resolve names against its definition scope).
            // Right edge = row width - 34 (frozen cardW-70); dimmed when disabled.
            CompToggle {
                row: parent.row; enb: parent.enabled
                visible: row.ctrl === "toggle"
                anchors.right: parent.right; anchors.rightMargin: 34
                y: parent.enabled ? 4 : 26
                opacity: parent.enabled ? 1 : 0.4
            }
            CompSegmented {
                row: parent.row
                visible: row.ctrl === "segmented"
                anchors.right: parent.right; anchors.rightMargin: 34
                y: row.descInline ? 40 : (enabled ? 2 : 26)
                opacity: parent.enabled ? 1 : 0.4
            }
            CompDropdown {
                row: parent.row
                visible: row.ctrl === "dropdown"
                anchors.right: parent.right; anchors.rightMargin: 34
                y: parent.enabled ? 2 : 26
                opacity: parent.enabled ? 1 : 0.4
            }
            CompSwatches {
                row: parent.row
                visible: row.ctrl === "swatches" || row.ctrl === "swatches5" || row.ctrl === "swatches4"
                anchors.right: parent.right; anchors.rightMargin: 34
                y: row.ctrl === "swatches" && root.tab === "geral" ? 74 : (enabled ? 2 : 26)
                opacity: parent.enabled ? 1 : 0.4
            }
            CompSlider {
                row: parent.row
                visible: row.ctrl === "slider"
                anchors.right: parent.right; anchors.rightMargin: 34
                y: parent.enabled ? 0 : 26
                opacity: parent.enabled ? 1 : 0.4
            }
            CompButton {
                row: parent.row
                visible: row.ctrl === "button"
                anchors.right: parent.right; anchors.rightMargin: 34
                y: parent.enabled ? 0 : 26
                opacity: parent.enabled ? 1 : 0.4
            }
            CompTextValue {
                row: parent.row
                visible: row.ctrl === "textvalue"
                anchors.right: parent.right; anchors.rightMargin: 34
                y: parent.enabled ? 2 : 26
                opacity: parent.enabled ? 1 : 0.4
            }
            CompChevron {
                row: parent.row
                visible: row.ctrl === "chevron"
                anchors.right: parent.right; anchors.rightMargin: 34
                y: parent.enabled ? 5 : 26
                opacity: parent.enabled ? 1 : 0.4
            }

            Keys.onUpPressed: {
                var list = root.colList(col);
                var idx = -1;
                for (var i = 0; i < list.length; i++) if (list[i].item === this) { idx = i; break; }
                var p = root.navRow(col, idx, -1);
                if (p) p.forceActiveFocus();
                else root.focusFirst();   // first row UP returns to the active pill
            }
            Keys.onDownPressed: {
                var list2 = root.colList(col);
                var idx2 = -1;
                for (var j = 0; j < list2.length; j++) if (list2[j].item === this) { idx2 = j; break; }
                var n = root.navRow(col, idx2, 1);
                if (n) n.forceActiveFocus();
                else {
                    var other = root.firstEnabledRow(col === "left" ? "right" : "left");
                    if (other) other.forceActiveFocus();
                }
            }
            Keys.onLeftPressed: {
                if (row.ctrl === "swatches" && enabled) return;   // control consumes
                var o = root.firstEnabledRow(col === "left" ? "right" : "left");
                if (o) o.forceActiveFocus();
            }
            Keys.onRightPressed: {
                if (row.ctrl === "swatches" && enabled) return;
                var o2 = root.firstEnabledRow(col === "left" ? "right" : "left");
                if (o2) o2.forceActiveFocus();
            }
            Keys.onReturnPressed: act()
            Keys.onEnterPressed: act()

            function act() {
                if (row.key === "resume") settings.resume = !settings.resume;
                else if (row.key === "hwdec") settings.hwdec = !settings.hwdec;
            }
            Component.onCompleted: {
                root.colList(col).push({ item: this, enabled: enabled });
            }
        }

    // ---------------------------------------------------------------- controls
    component CompToggle: Item {
        id: togRoot
        property var row
        property bool enb
        width: 64; height: 36
        readonly property bool on: enb
            ? (row.key === "resume" ? settings.resume
               : row.key === "hwdec" ? settings.hwdec : false)
            : row.frozenOn === true   // disabled rows keep the frozen on/off state
        Rectangle {   // track
            anchors.fill: parent
            radius: 18
            color: on ? theme.accent : theme.stroke
        }
        Rectangle {   // knob
            y: 4
            x: on ? 32 : 4
            width: 28; height: 28
            radius: 14
            color: theme.text
        }
    }

    component CompSegmented: Item {
        id: segRoot
        property var row
        readonly property var rowValue: row.value
        width: segRow.childrenRect.width + 8
        height: 40
        Rectangle {   // container r20
            anchors.fill: parent
            radius: 20
            color: theme.surface2
        }
        Row {
            id: segRow
            anchors.centerIn: parent
            spacing: 0
            Repeater {
                model: row.options || []
                delegate: Rectangle {
                    required property var modelData   // the option text (attached role)
                    height: 32
                    width: optText.implicitWidth + 32
                    radius: 16
                    color: segRoot.rowValue === modelData ? theme.stroke : "transparent"
                    Text {
                        id: optText
                        anchors.centerIn: parent
                        text: modelData
                        color: segRoot.rowValue === modelData ? theme.text : theme.textDim
                        font.pixelSize: 18
                        font.family: theme.tvTextFont
                    }
                }
            }
        }
    }

    component CompDropdown: Item {
        property var row
        width: ddText.implicitWidth + 24 + 14 + 20
        height: 40
        Rectangle {   // pill
            anchors.fill: parent
            radius: 20
            color: theme.surface2
        }
        Text {
            id: ddText
            x: 24
            anchors.verticalCenter: parent.verticalCenter
            text: row.value || ""
            color: theme.text; font.pixelSize: 20
            font.family: theme.tvTextFont
        }
        Image {
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            width: 14; height: 14
            source: "assets/chevron-down.svg"
        }
    }

    component CompSwatches: Item {
        id: swRoot
        property var row
        readonly property var colors: row.ctrl === "swatches" ? root.accents
            : row.ctrl === "swatches5"
                ? ["#FFFFFF", "#FF7A2F", "#3ECF7A", "#E8A33D", "#8E8E93"]
                : ["#000000", "#FFFFFF", "#17181D", "#2A2B32"]
        readonly property int sel: row.ctrl === "swatches"
            ? root.accents.findIndex(function (c) { return c.toLowerCase() === String(settings.accent).toLowerCase(); })
            : row.ctrl === "swatches5" ? 0 : 1
        width: swRow.width
        height: 40
        Row {
            id: swRow
            spacing: 16
            Repeater {
                model: swRoot.colors
                delegate: Rectangle {
                    required property var modelData   // the swatch color (attached role)
                    required property int index
                    width: 40; height: 40
                    radius: 20
                    color: modelData
                    border.width: index === swRoot.sel ? 2 : 0
                    border.color: theme.text
                }
            }
        }
    }

    component CompSlider: Item {
        property var row
        width: 280 + 29 + 46
        height: 24
        Rectangle {   // track
            y: 9
            width: 280; height: 6
            radius: 3
            color: theme.stroke
        }
        Rectangle {   // fill
            y: 9
            width: 280 * ((row.value || 0) / 100)
            height: 6
            radius: 3
            color: theme.accent
        }
        Rectangle {   // knob
            y: 0
            x: 280 * ((row.value || 0) / 100) - 12
            width: 24; height: 24
            radius: 12
            color: theme.text
        }
        Text {
            x: 280 + 29
            y: 2
            text: (row.value || 0) + "%"
            color: theme.text; font.pixelSize: 20
            font.family: theme.tvTextFont
        }
    }

    component CompButton: Item {
        property var row
        width: btnText.implicitWidth + 24 + 20 + 8 + 24
        height: 48
        Rectangle {
            anchors.fill: parent
            radius: 24
            color: row.filled ? theme.accent : "transparent"
            border.width: row.filled ? 0 : 1
            border.color: theme.strokeStrong
        }
        Image {
            x: 24
            anchors.verticalCenter: parent.verticalCenter
            width: 20; height: 20
            source: row.icon ? row.icon : ""
        }
        Text {
            id: btnText
            x: 52
            anchors.verticalCenter: parent.verticalCenter
            text: row.value || ""
            color: theme.text; font.pixelSize: 20; font.weight: Font.DemiBold
            font.family: theme.tvTextFont
        }
    }

    component CompTextValue: Item {
        property var row
        width: tvText.implicitWidth
        height: 24
        Text {
            id: tvText
            anchors.verticalCenter: parent.verticalCenter
            text: row.value || ""
            color: theme.text; font.pixelSize: 22
            font.family: theme.tvTextFont
        }
    }

    component CompChevron: Item {
        property var row
        width: 14; height: 14
        Image {
            anchors.verticalCenter: parent.verticalCenter
            width: 14; height: 14
            source: "assets/chevron-down.svg"
        }
    }

    // ---------------------------------------------------------------- data
    function tabData() {
        var D = {
            geral: {
                title: "Ajustes", sub: "Deixe o player do seu jeito",
                left: [
                    { card: "AparÃªncia", rows: [
                        { key: "idioma", title: "Idioma", desc: "14 idiomas, trocados ao vivo.", ctrl: "dropdown", value: "PortuguÃªs", enabled: false },
                        { key: "accent", title: "Cor de destaque", desc: "Brasa Ã© a cor padrÃ£o do Refrata.", ctrl: "swatches", enabled: true }
                    ] },
                    { card: "ReproduÃ§Ã£o", rows: [
                        { key: "resume", title: "Retomar de onde parou", desc: "Guarda a posiÃ§Ã£o a cada 30 segundos.", ctrl: "toggle", enabled: true }
                    ] }
                ],
                right: [
                    { static: true },
                    { card: "DecodificaÃ§Ã£o & Chromecast", rows: [
                        { key: "codec", title: "Codec padrÃ£o", descInline: "Cinza = indisponÃ­vel neste dispositivo.", ctrl: "segmented", options: ["Auto", "AV1", "VP9", "HEVC", "H.264", "MPEG-2", "VC-1"], value: "Auto", enabled: false },
                        { key: "chromecast", title: "Chromecast", ctrl: "dropdown", value: "Living Room", enabled: false }
                    ] }
                ]
            },
            reproducao: {
                title: "ReproduÃ§Ã£o", sub: "Playback e controles do player.",
                left: [ { card: "Playback", rows: [
                    { key: "resume", title: "Retomar de onde parou", desc: "Guarda a posiÃ§Ã£o a cada 30 segundos.", ctrl: "toggle", enabled: true },
                    { key: "hwdec", title: "DecodificaÃ§Ã£o por hardware", desc: "ativo â€” avcodec-hw any.", ctrl: "toggle", enabled: true },
                    { key: "skipintro", title: "Pular abertura automÃ¡tica", desc: "Detecta intro por silÃªncio e avanÃ§a.", ctrl: "toggle", enabled: false },
                    { key: "netcache", title: "Streaming de rede", desc: "Cache de conteÃºdo de rede: mais cache = mais fluidez em redes instÃ¡veis.", ctrl: "segmented", options: ["Auto", "Leve", "PadrÃ£o", "Pesado"], value: "Auto", enabled: false }
                ] } ],
                right: [ { card: "Controles do player", rows: [
                    { key: "seek", title: "Intervalo de seek", desc: "Passos do D-pad Â±10s.", ctrl: "segmented", options: ["5s", "10s", "30s"], value: "10s", enabled: false },
                    { key: "thumbprog", title: "Progresso na miniatura", desc: "Trilha accent no cartÃ£o.", ctrl: "toggle", enabled: false },
                    { key: "ctrlfade", title: "Controles somem apÃ³s", desc: "Overlay em repouso.", ctrl: "dropdown", value: "4 segundos", enabled: false }
                ] } ]
            },
            som: {
                title: "Som", sub: "SaÃ­da, normalizaÃ§Ã£o e equalizaÃ§Ã£o.",
                left: [ { card: "SaÃ­da de Ã¡udio", rows: [
                    { key: "device", title: "Dispositivo", desc: "HDMI/ARC, Bluetooth ou interno.", ctrl: "dropdown", value: "TV speakers", enabled: false },
                    { key: "normalize", title: "NormalizaÃ§Ã£o de volume", desc: "Alvo ReplayGain âˆ’14 LUFS.", ctrl: "toggle", enabled: false, frozenOn: true },
                    { key: "downmix", title: "Downmix de canais", desc: "EstÃ©reo forÃ§ado em TVs 2.0.", ctrl: "segmented", options: ["Auto", "EstÃ©reo", "5.1"], value: "Auto", enabled: false }
                ] } ],
                right: [ { card: "Equalizador", rows: [
                    { key: "eqpreset", title: "Preset", desc: "Curva de equalizaÃ§Ã£o ativa.", ctrl: "segmented", options: ["Flat", "Filme", "MÃºsica", "Voz"], value: "Flat", enabled: false },
                    { key: "eqgain", title: "Ganho global", desc: "Offset pÃ³s-equalizaÃ§Ã£o.", ctrl: "dropdown", value: "+2 dB", enabled: false },
                    { key: "eqdialog", title: "Realce de diÃ¡logo", desc: "Vozes elevadas em 5.1.", ctrl: "toggle", enabled: false }
                ] } ]
            },
            legendas: {
                title: "Legendas", sub: "AparÃªncia, fonte e busca automÃ¡tica.",
                left: [ { card: "AparÃªncia da legenda", rows: [
                    { key: "subsize", title: "Tamanho", desc: "Aumento percentual sobre o tamanho padrÃ£o.", ctrl: "slider", value: 100, enabled: false },
                    { key: "subcolor", title: "Cor do texto", desc: "Legibilidade sobre cenas escuras.", ctrl: "swatches5", enabled: false },
                    { key: "subbox", title: "Caixa de fundo", desc: "Contraste sob luz ambiente.", ctrl: "segmented", options: ["Nenhuma", "Caixa", "Half"], value: "Caixa", enabled: false },
                    { key: "subboxcolor", title: "Cor da caixa", desc: "Cor do fundo atrÃ¡s do texto.", ctrl: "swatches4", enabled: false },
                    { key: "subboxsize", title: "Tamanho da caixa", desc: "ExtensÃ£o do fundo ao redor do texto.", ctrl: "slider", value: 100, enabled: false }
                ] } ],
                right: [ { card: "Fonte & busca", rows: [
                    { key: "subfont", title: "Fonte", desc: "Tipografia das legendas.", ctrl: "dropdown", value: "Inter", enabled: false },
                    { key: "subsearch", title: "Buscar automaticamente", desc: "OpenSubtitles + embutidas.", ctrl: "toggle", enabled: false, frozenOn: true },
                    { key: "sublang", title: "Idioma preferido", desc: "Ordem de match dos resultados.", ctrl: "dropdown", value: "PortuguÃªs", enabled: false }
                ] } ]
            },
            biblioteca: {
                title: "Biblioteca", sub: "Pastas, scan e metadados.",
                left: [ { card: "Pastas monitoradas", rows: [
                    { key: "libmovies", title: "Filmes", desc: "ColeÃ§Ã£o de mÃ­dia local.", ctrl: "dropdown", value: "Videos/Filmes", enabled: false },
                    { key: "libseries", title: "SÃ©ries", desc: "EpisÃ³dios por temporada.", ctrl: "dropdown", value: "Videos/SÃ©ries", enabled: false },
                    { key: "libscan", title: "Escanear ao abrir", desc: "FSS no runtime Android.", ctrl: "toggle", enabled: false }
                ] } ],
                right: [ { card: "Metadados & cache", rows: [
                    { key: "liblang", title: "Idioma dos metadados", desc: "TÃ­tulos e sinopses.", ctrl: "dropdown", value: "pt-BR", enabled: false },
                    { key: "libcovers", title: "Capas online", desc: "OMDb / TheTVDB.", ctrl: "toggle", enabled: false, frozenOn: true },
                    { key: "libcache", title: "Cache de capas", desc: "1,2 GB em cache.", ctrl: "button", icon: "assets/trash.svg", value: "Limpar cache", enabled: false }
                ] } ]
            },
            sistema: {
                title: "Sistema", sub: "Updates, logs e armazenamento.",
                left: [ { card: "Sistema", rows: [
                    { key: "updchannel", title: "Canal de atualizaÃ§Ã£o", desc: "EstÃ¡vel ou beta do fork.", ctrl: "dropdown", value: "EstÃ¡vel", enabled: false },
                    { key: "logs", title: "Logs de diagnÃ³stico", desc: "Anel de debug no device.", ctrl: "segmented", options: ["Off", "AnÃ´nimo", "Completo"], value: "AnÃ´nimo", enabled: false },
                    { key: "telemetry", title: "Telemetria", desc: "MÃ©tricas de crash anÃ´nimas.", ctrl: "toggle", enabled: false }
                ] } ],
                right: [ { card: "Armazenamento", rows: [
                    { key: "netcache2", title: "Cache de rede", desc: "2,4 GB em cache.", ctrl: "button", icon: "assets/trash.svg", value: "Limpar cache", enabled: false },
                    { key: "freespace", title: "EspaÃ§o livre", desc: "128 GB disponÃ­veis.", ctrl: "textvalue", value: "128 GB", enabled: false },
                    { key: "backup", title: "Backup de configuraÃ§Ãµes", desc: "Exporta prefs via adb.", ctrl: "toggle", enabled: false, frozenOn: true }
                ] } ]
            },
            sobre: {
                title: "Sobre", sub: "O fork Refrata4TV.",
                left: [ { card: "Sobre", staticTop: true, spacing: 16, rows: [
                    { key: "licenca", title: "LicenÃ§a Â· GPL-3.0", ctrl: "chevron", enabled: false },
                    { key: "source", title: "CÃ³digo-fonte Â· github/Refrata4TV", ctrl: "chevron", enabled: false },
                    { key: "credits", title: "CrÃ©ditos Â· LucsLabs Studios & VideoLAN", ctrl: "chevron", enabled: false }
                ] } ],
                right: [ { card: "AtualizaÃ§Ãµes", rows: [
                    { key: "updchannel2", title: "Canal de atualizaÃ§Ã£o", desc: "EstÃ¡vel ou beta do fork.", ctrl: "dropdown", value: "EstÃ¡vel", enabled: false },
                    { key: "checknow", title: "Verificar agora", desc: "Checa upstream via GitHub.", ctrl: "button", icon: "assets/refresh.svg", value: "Verificar", filled: true, enabled: false },
                    { key: "changelog", title: "Changelog", desc: "Notas da v2.2.1-tv.1.", ctrl: "button", icon: "assets/list.svg", value: "Abrir", enabled: false }
                ] } ]
            }
        };
        return D[root.tab];
    }
}
