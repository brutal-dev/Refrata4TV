import QtQuick

// Frame 06 · A seguir (19:134), geometry node by node from the frozen frame:
// header 150/186/262; shuffle @(1480,196) and repeat @(1540,196) icon-only buttons (28px icons
// in 56px hit boxes), Limpar fila 168x56 @(1672,180) (icon 20 @(24,18), label @(54,17) 18px);
// rows 1760x88 @(80, 320+100n) — current row: accent-soft bg + equalizer bars 6px wide at
// (24,46)/(36,34)/(48,42)/(60,30) (47:118-121) + accent title; other rows: index @(32,30) 20px;
// thumb 56x56 @(88,16) + note 28; title @(170,16) 22 Bold; sub @(170,50) 18; hint @(80,850) 16px.
// Real data — player.queue (QueueModel). The mock's per-row artist is not on queue entries;
// omitted until entries carry it.
Item {
    id: root

    signal playListRequested(var paths, int idx)

    readonly property var queue: player.queue

    // W-FIX-1 (2026-12-22): focus entry point — shuffle control (header row, always present).
    function focusFirst() { shuffleBtn.forceActiveFocus(); }

    function fmt(ms) {
        var s = Math.max(0, Math.floor((ms || 0) / 1000))
        var m = Math.floor(s / 60), r = s % 60
        var h = Math.floor(m / 60)
        return (h > 0 ? h + ":" + (m % 60 < 10 ? "0" + (m % 60) : m % 60) : "" + m) + ":" + (r < 10 ? "0" + r : r)
    }

    // ---- header (19:157/158/159) ----
    Text { x: 80; y: 150; text: "REPRODUÇÃO"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
    Text { x: 80; y: 186; text: "A seguir"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.tvDisplayFont }
    Text {
        x: 80; y: 262
        text: player.queueCount + (player.queueCount === 1 ? " item na fila" : " itens na fila")
              + (player.hasMedia ? " · tocando agora" : "")
        color: theme.textDim; font.pixelSize: 20
    }

    // ---- queue controls (22:184/22:186 icon buttons; 48:119 Limpar fila) ----
    Rectangle {
        id: shuffleBtn
        objectName: "queue-shuffle"   // focus identity (regression anchor)
        x: 1466; y: 182
        width: 56; height: 56
        radius: 28
        color: "transparent"
        focus: true
        Image { anchors.centerIn: parent; width: 28; height: 28; source: "assets/shuffle28.svg" }
        Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
    }
    Rectangle {
        id: repeatBtn
        x: 1526; y: 182
        width: 56; height: 56
        radius: 28
        color: "transparent"
        focus: true
        Image { anchors.centerIn: parent; width: 28; height: 28; source: "assets/repeat28.svg" }
        Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
    }
    Rectangle {
        id: clearQueueBtn
        x: 1672; y: 180
        width: 168; height: 56
        radius: 28
        color: "transparent"
        border.width: 1
        border.color: theme.strokeStrong
        focus: true
        Image { x: 24; y: 18; width: 20; height: 20; source: "assets/trash.svg" }
        Text { x: 54; y: 17; text: "Limpar fila"; color: theme.text; font.pixelSize: 18 }
        Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
    }

    // ---- queue rows (19:162..19:186: y 320 step 100) ----
    ListView {
        id: queueList
        x: 80; y: 320
        width: 1760; height: 488
        clip: true
        focus: true
        spacing: 12
        model: root.queue

        delegate: Item {
            required property int index
            required property var modelData
            width: 1760; height: 88
            readonly property bool current: index === player.currentIndex

            Rectangle {   // row bg: accent-soft on the current line (19:162)
                objectName: "queue-row"   // focus identity (regression anchor)
                width: 1760; height: 88
                radius: 14
                color: current ? theme.accentSoft : theme.surface
                focus: true

                Repeater {   // equalizer on the current line (47:118-121)
                    model: current ? [12, 24, 16, 28] : []
                    delegate: Rectangle {
                        required property int index
                        required property int modelData
                        x: 24 + index * 12
                        y: 58 - modelData
                        width: 6; height: modelData
                        radius: 3
                        color: theme.accent
                    }
                }
                Text {   // queue position on the other lines (19:172 @(32,30) h24 -> 20)
                    visible: !current
                    x: 32; y: 30
                    text: index + 1
                    color: theme.textDim; font.pixelSize: 20
                }
                Rectangle {   // thumb 56x56 @(88,16) (19:173) + note 28 (22:192)
                    x: 88; y: 16
                    width: 56; height: 56
                    radius: 12
                    color: theme.surface2
                    Image { anchors.centerIn: parent; width: 28; height: 28; source: "assets/note28.svg"
                            opacity: 1 }
                }
                Text {   // title @(170,16) h27 -> 22 Bold; accent on the current line (measured)
                    x: 170; y: 16
                    width: 1200
                    elide: Text.ElideRight
                    text: modelData.title || modelData.path
                    color: current ? theme.accent : theme.text
                    font.pixelSize: 22; font.weight: Font.Bold
                }
                Text {   // sub @(170,50) h21 -> 18 (19:175); artist/duration joined from the
                    // library row (tagged files only — untagged media shows dur · path)
                    x: 170; y: 50
                    width: 1200
                    elide: Text.ElideRight
                    text: {
                        var i = (typeof library !== "undefined" && library) ? library.info(modelData.path) : {}
                        var parts = []
                        if (i.artist) parts.push(i.artist)
                        if (i.duration) parts.push(root.fmt(i.duration))
                        parts.push(modelData.path)
                        return parts.join(" · ")
                    }
                    color: theme.textDim; font.pixelSize: 18
                }
                Rectangle { anchors.fill: parent; radius: 14; color: "transparent"
                            border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
                Keys.onReturnPressed: root.playListRequested(queueList.model.map(function (q) { return q.path }), index)
                Keys.onEnterPressed: root.playListRequested(queueList.model.map(function (q) { return q.path }), index)
            }
        }
    }

    // ---- hint (19:191 @(80,850) h19 -> 16px) ----
    Text {
        x: 80; y: 850
        text: "Linha atual = fundo accent-soft + equalizer; OK pausa/retoma; Menu = mover/remover."
        color: theme.textDim; font.pixelSize: 16
    }
}