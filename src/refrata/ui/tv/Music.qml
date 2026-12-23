import QtQuick

// Frame 05 · Músicas (11:106), geometry node by node from the frozen frame:
// header 150/186/262; dock "ouvindo agora" 1760x132 @(80,320) — art 88 @(24,22) + note 36,
// OUVINDO AGORA @(140,26) 16px, title @(140,54) 26 Bold, sub @(140,90) 18, equalizer bars
// 46:118-121 @(1430..1466), prev 56 @(1496,38), play disc rings 84/80/72 @(1576,24) + glyph 30
// @(1603,51), next 56 @(1684,38); "Para ouvir" @(80,510) 32 Bold; cover shelf 190x190 step 300
// @(80,580) with note 40 + title @(y790) 20 Bold + artist @(y820) 18; hint @(80,1020) 16px.
// Real data — library.musicModel / player. The mock's "álbuns · tempo total" in the sub and the
// artist·album·position in the dock are data gaps where the stub/library carry nothing.
Item {
    id: root

    signal playRequested(string path)

    // S2: real library (audio filter)
    readonly property var tracks: (typeof library !== "undefined" && library !== null) ? library.musicModel : []

    function hm(hours) {   // hours float -> "H:MM" (the header's "no total")
        var h = Math.floor(hours)
        var m = Math.round((hours - h) * 60)
        if (m === 60) { h += 1; m = 0 }
        return h + ":" + (m < 10 ? "0" + m : m)
    }

    function dockSub() {
        var parts = []
        if (player.artist) parts.push(player.artist)
        if (player.album) parts.push(player.album)
        if (player.hasMedia && player.queueCount > 1)
            parts.push((player.currentIndex + 1) + " de " + player.queueCount)
        return parts.length ? parts.join(" · ") : "Escolha uma faixa abaixo"
    }

    // W-FIX-1 (2026-12-22): focus entry point — dock prev (first focusable, declaration order).
    function focusFirst() { dockPrev.forceActiveFocus(); }

    // ---- header (11:129/130/131) ----
    Text { x: 80; y: 150; text: "BIBLIOTECA"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
    Text { x: 80; y: 186; text: "Músicas"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.tvDisplayFont }
    Text {
        x: 80; y: 262
        text: (typeof library !== "undefined" && library !== null)
              ? library.audioCount + (library.audioCount === 1 ? " faixa" : " faixas") + " · " + library.albumCount +
                (library.albumCount === 1 ? " álbum" : " álbuns") + " · " + root.hm(library.audioHours) + " no total"
              : "Sem biblioteca"
        color: theme.textDim; font.pixelSize: 20
    }

    // ---- now-playing dock (11:132 @(80,320) 1760x132) ----
    Rectangle {
        x: 80; y: 320
        width: 1760; height: 132
        radius: 24
        color: theme.surface

        Rectangle {   // art 88x88 @(24,22) (11:133) + note 36 (32:304)
            x: 24; y: 22
            width: 88; height: 88
            radius: 14
            color: theme.surface2
            Image { anchors.centerIn: parent; width: 36; height: 36; source: "assets/note28.svg" }
        }
        Text { x: 140; y: 26; text: "OUVINDO AGORA"; color: theme.accent; font.pixelSize: 16; font.weight: Font.Bold; font.letterSpacing: 2 }
        Text {
            x: 140; y: 54
            width: 900
            elide: Text.ElideRight
            text: player.title !== "" ? player.title : "Nada tocando"
            color: theme.text; font.pixelSize: 26; font.weight: Font.Bold
        }
        Text {
            x: 140; y: 90
            width: 900
            elide: Text.ElideRight
            text: root.dockSub()
            color: theme.textDim; font.pixelSize: 18
        }
        Repeater {   // equalizer (46:118-121); the band speaks of the loaded track, so it shows
            model: player.hasMedia ? [[1430, 68, 12], [1442, 56, 24], [1454, 64, 16], [1466, 52, 28]] : []
            delegate: Rectangle {
                required property var modelData
                x: modelData[0]; y: modelData[1]
                width: 6; height: modelData[2]
                radius: 3
                color: theme.accent
            }
        }
        Rectangle {   // prev 56 @(1496,38) (46:122), icon 24 @(1512,54)
            id: dockPrev
            objectName: "dock-prev"   // focus identity (regression anchor)
            x: 1496; y: 38
            width: 56; height: 56
            radius: 28
            color: theme.surface2
            focus: true
            Image { anchors.centerIn: parent; width: 24; height: 24; source: "assets/prev.svg" }
            Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
            Keys.onReturnPressed: player.previous()
            Keys.onEnterPressed: player.previous()
        }
        Item {        // play disc: rings 84/80 (46:127/126) + accent 72 (46:128) @(1582,30), glyph 30 @(1603,51)
            x: 1576; y: 24
            width: 84; height: 84
            Rectangle { anchors.centerIn: parent; width: 84; height: 84; radius: 42; color: theme.accent; opacity: 0.15 }
            Rectangle { anchors.centerIn: parent; width: 80; height: 80; radius: 40; color: theme.accent; opacity: 0.30 }
            Rectangle {
                id: dockPlay
                anchors.centerIn: parent
                width: 72; height: 72
                radius: 36
                color: theme.accent
                focus: true
                Image { anchors.centerIn: parent; width: 30; height: 30
                        source: player.playing ? "assets/pause36.svg" : "assets/play.svg" }
                Rectangle { anchors.fill: parent; radius: 36; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.text }
                Keys.onReturnPressed: player.togglePlay()
                Keys.onEnterPressed: player.togglePlay()
            }
        }
        Rectangle {   // next 56 @(1684,38) (46:132), icon 24 @(1700,54)
            x: 1684; y: 38
            width: 56; height: 56
            radius: 28
            color: theme.surface2
            focus: true
            Image { anchors.centerIn: parent; width: 24; height: 24; source: "assets/next.svg" }
            Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
            Keys.onReturnPressed: player.next()
            Keys.onEnterPressed: player.next()
        }
    }

    // ---- shelf title (11:145 @(80,510) h39 -> 32 Bold) ----
    Text { x: 80; y: 510; text: "Para ouvir"; color: theme.text; font.pixelSize: 32; font.weight: Font.Bold; font.family: theme.tvDisplayFont }

    // ---- cover shelf (11:146..11:161: 190x190 step 300 @(80,580)) ----
    Flickable {
        x: 80; y: 580
        width: 1760; height: 270
        contentWidth: coverRow.width
        contentHeight: height
        clip: true
        Row {
            id: coverRow
            spacing: 110
            Repeater {
                id: coverRep
                model: root.tracks
                delegate: Item {
                    required property int index
                    required property var modelData
                    objectName: "cover-" + index   // focus identity (regression anchor)
                    width: 190; height: 270
                    focus: true
                    Rectangle {   // cover 190x190 (11:146) + note 40 (32:308)
                        width: 190; height: 190
                        radius: 16
                        color: theme.surface2
                        Image { anchors.fill: parent; source: model.thumb || ""; fillMode: Image.PreserveAspectCrop; visible: !!model.thumb }
                        Image { anchors.centerIn: parent; width: 40; height: 40; source: "assets/note28.svg"; visible: !model.thumb }
                    }
                    // focus = accent ring + glow (hint 11:164), around the cover
                    Rectangle { anchors.fill: parent; anchors.bottomMargin: 80; radius: 16; color: "transparent"
                                border.width: parent.activeFocus ? 6 : 0; border.color: theme.accent }
                    Text {   // title @(y790) -> dock-relative? shelf-relative: 790-580=210
                        y: 210
                        width: 190
                        elide: Text.ElideRight
                        text: modelData.title
                        color: theme.text; font.pixelSize: 20; font.weight: Font.Bold
                    }
                    Text {   // artist @(y820) -> 240
                        y: 240
                        width: 190
                        elide: Text.ElideRight
                        text: modelData.artist || ""
                        color: theme.textDim; font.pixelSize: 18
                    }
                    Keys.onLeftPressed: if (index > 0) coverRep.itemAt(index - 1).forceActiveFocus()
                    Keys.onRightPressed: if (index < root.tracks.length - 1) coverRep.itemAt(index + 1).forceActiveFocus()
                    Keys.onReturnPressed: root.playRequested(modelData.path)
                    Keys.onEnterPressed: root.playRequested(modelData.path)
                }
            }
        }
    }

    // ---- hint (11:164 @(80,1020) h19 -> 16px) ----
    Text {
        x: 80; y: 1020
        text: "Capa focada = anel accent + glow; OK toca a partir da faixa."
        color: theme.textDim; font.pixelSize: 16
    }
}