import QtQuick
import QtQuick.Layouts

// Frame 18 · Player · música (13:239): cover carousel over an accent glow, current-track
// title, and a glass dock (prev / play / now-playing well / shuffle-repeat-queue / volume).
// The shell loads this instead of PlayerOverlay.qml while `player.isAudio`. Design canvas
// 1920x1080: glow ellipse 1100 @(410,-150); covers 200/260/340/260/200 gap 60, vertical
// centres on y=510, centre cover carries a 3px accent ring; dock 1400x96 r32 @(260,830).
// D-pad: OK play/pause · ←→ ±10s · ↑↓ volume · Back sai.
Item {
    id: mp
    anchors.fill: parent
    focus: true

    signal backRequested()

    // ---- backdrop: bg + accent radial glow (design ellipse 13:240) ----
    Rectangle { anchors.fill: parent; color: theme.bg }
    Item {
        width: 1100
        height: 1100
        x: (parent.width - 1100) / 2          // design x=410 on the 1920 canvas
        y: -150
        Rectangle {
            anchors.fill: parent
            radius: 550
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.22) }
                GradientStop { position: 0.55; color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.07) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }
    }

    // ---- header (centred): OUVINDO AGORA · album · artist · position ----
    ColumnLayout {
        anchors.top: parent.top
        anchors.topMargin: 100
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        Text { Layout.alignment: Qt.AlignHCenter; text: "OUVINDO AGORA"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 3 }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: player.album !== "" ? player.album : (player.title !== "" ? player.title : "—")
            color: theme.text; font.pixelSize: 44; font.weight: Font.Light; font.family: theme.displayFont
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: (player.artist !== "" ? player.artist + " · " : "")
                  + (player.queueCount > 1 ? (player.currentIndex + 1) + " de " + player.queueCount : "agora")
            color: theme.textDim; font.pixelSize: 20
        }
    }

    // ---- cover carousel: 5 covers, centre = current track with accent ring ----
    Row {
        id: carousel
        anchors.horizontalCenter: parent.horizontalCenter
        y: 340                      // centre cover top (340..680); sides align on centre y=510
        height: 340
        spacing: 60
        Repeater {
            model: player.queueCount > 0 ? Math.min(5, player.queueCount) : 1
            delegate: Item {
                required property int index
                readonly property int dist: Math.abs(index - player.currentIndex)
                readonly property int size: dist === 0 ? 340 : dist === 1 ? 260 : 200
                width: size
                height: size
                anchors.verticalCenter: parent.verticalCenter
                visible: dist <= 2
                Rectangle {
                    anchors.fill: parent
                    radius: 24
                    color: theme.surface2
                    border.width: parent.dist === 0 ? 3 : 0
                    border.color: theme.accent
                    Image {
                        anchors.fill: parent
                        anchors.margins: parent.dist === 0 ? 3 : 0
                        source: parent.dist === 0 ? player.artwork : ""
                        fillMode: Image.PreserveAspectCrop
                        visible: source !== ""
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "♫"
                        color: theme.textFaint
                        font.pixelSize: parent.dist === 0 ? 44 : 28
                        visible: !(parent.dist === 0 && player.artwork !== "")
                    }
                }
                Keys.onLeftPressed: if (index > 0) parent.itemAt(index - 1).forceActiveFocus()
                Keys.onRightPressed: if (index < parent.count - 1) parent.itemAt(index + 1).forceActiveFocus()
            }
        }
    }

    // ---- current track title under the carousel (design y=730, 28px Semibold) ----
    Text {
        anchors.top: carousel.bottom
        anchors.topMargin: 54
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 320
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        text: player.title !== "" ? player.title : player.currentPath
        color: theme.text; font.pixelSize: 28; font.weight: Font.DemiBold
    }

    // ---- glass dock (38:298: 1400x96 r32 @(260,830), glass 70%) ----
    Rectangle {
        id: dock
        width: 1400
        height: 96
        radius: 32
        color: theme.glass
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 154          // 1080 - (830 + 96)

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            spacing: 8

            // prev · play · next (play = 78px accent with glow ring, design 38:304)
            Rectangle {
                Layout.preferredWidth: 56; Layout.preferredHeight: 56; Layout.alignment: Qt.AlignVCenter
                radius: 28; color: theme.glassStrong; focus: true
                Text { anchors.centerIn: parent; text: "⏮"; color: theme.text; font.pixelSize: 24 }
                Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                Keys.onReturnPressed: player.previous()
                Keys.onEnterPressed: player.previous()
            }
            Item {
                Layout.preferredWidth: 78; Layout.preferredHeight: 78; Layout.alignment: Qt.AlignVCenter
                Rectangle {   // glow rings (design ellipses 38:303/38:304/38:305)
                    anchors.centerIn: parent
                    width: 78; height: 78; radius: 39
                    color: "transparent"
                    border.width: 1
                    border.color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.45)
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 66; height: 66; radius: 33
                    color: "transparent"
                    border.width: 2
                    border.color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.75)
                }
                Rectangle {
                    id: playBtn
                    anchors.centerIn: parent
                    width: 54; height: 54; radius: 27
                    color: theme.accent
                    focus: true
                    Text { anchors.centerIn: parent; text: player.playing ? "⏸" : "▶"; color: theme.onAccent; font.pixelSize: 22 }
                    Rectangle { anchors.fill: parent; radius: 27; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.text }
                    Keys.onReturnPressed: player.togglePlay()
                    Keys.onEnterPressed: player.togglePlay()
                }
            }
            Rectangle {
                Layout.preferredWidth: 56; Layout.preferredHeight: 56; Layout.alignment: Qt.AlignVCenter
                radius: 28; color: theme.glassStrong; focus: true
                Text { anchors.centerIn: parent; text: "⏭"; color: theme.text; font.pixelSize: 24 }
                Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; border.width: activeFocus ? 3 : 0; border.color: theme.accent }
                Keys.onReturnPressed: player.next()
                Keys.onEnterPressed: player.next()
            }

            // now-playing well (38:313: 790x60 r18, black 42%): cover · title/artist · eq · time
            Rectangle {
                Layout.preferredWidth: 790; Layout.preferredHeight: 60; Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: 8
                radius: 18
                color: "#6B000000"
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12
                    Rectangle {
                        Layout.preferredWidth: 44; Layout.preferredHeight: 44; Layout.alignment: Qt.AlignVCenter
                        radius: 10; color: theme.surface2
                        Text { anchors.centerIn: parent; text: "♫"; color: theme.textFaint; font.pixelSize: 20 }
                    }
                    ColumnLayout {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 0
                        Text { Layout.fillWidth: true; elide: Text.ElideRight; text: player.title !== "" ? player.title : player.currentPath; color: theme.text; font.pixelSize: 20; font.weight: Font.DemiBold }
                        Text { Layout.fillWidth: true; elide: Text.ElideRight
                               text: [player.artist, player.album].filter(Boolean).join(" · ") !== "" ? [player.artist, player.album].filter(Boolean).join(" · ") : "—"
                               color: theme.textDim; font.pixelSize: 16 }
                    }
                    // equalizer (38:321..38:324: 4 bars 4px, accent 85%)
                    Row {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: 20
                        spacing: 3
                        Repeater {
                            model: [10, 20, 14, 24]
                            delegate: Rectangle {
                                required property int index
                                required property var modelData
                                width: 4; radius: 2
                                color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.85)
                                height: modelData
                                anchors.verticalCenter: parent.verticalCenter
                                SequentialAnimation on height {
                                    running: player.playing && !theme.reduceMotion
                                    loops: Animation.Infinite
                                    NumberAnimation { to: modelData * 0.4; duration: 300 + index * 90 }
                                    NumberAnimation { to: Math.min(24, modelData * 1.3); duration: 380 + index * 70 }
                                }
                            }
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        Layout.alignment: Qt.AlignVCenter
                        text: fmt(player.time) + " / " + fmt(player.length)
                        color: theme.textDim; font.pixelSize: 16
                    }
                }
                // progress (38:326/38:327: 766x3 at the well bottom, accent fill)
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 2
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 766; height: 3; radius: 2; color: "#1FFFFFFF"
                    Rectangle {
                        anchors.left: parent.left; height: 3; radius: 2
                        width: player.seekable ? 766 * player.time / player.length : 0
                        color: theme.accent
                    }
                }
            }

            // right group: shuffle · repeat · queue (visual in this increment) + volume
            Repeater {
                model: 3
                delegate: Rectangle {
                    required property int index
                    Layout.preferredWidth: 48; Layout.preferredHeight: 48; Layout.alignment: Qt.AlignVCenter
                    radius: 24; color: theme.glassStrong
                    Text { anchors.centerIn: parent; text: ["⤨", "🔁", "≡"][index]; color: theme.text; font.pixelSize: 20 }
                }
            }
            Rectangle {
                Layout.preferredWidth: 44; Layout.preferredHeight: 44; Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: 8
                radius: 22; color: theme.glassStrong
                Text { anchors.centerIn: parent; text: "🔊"; color: theme.text; font.pixelSize: 18 }
            }
            Item {
                Layout.preferredWidth: 110; Layout.preferredHeight: 5; Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: 8
                Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 5; radius: 3; color: "#40FFFFFF"
                    Rectangle { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; height: 5; radius: 3
                                width: parent.width * player.volume / 100; color: "#B3F5F5F7" } }
            }
        }
    }

    function fmt(ms) {
        var s = Math.max(0, Math.floor(ms / 1000))
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60
        var mm = h > 0 ? (m < 10 ? "0" + m : "" + m) : "" + m
        return (h > 0 ? h + ":" : "") + mm + ":" + (r < 10 ? "0" + r : "" + r)
    }

    Keys.onLeftPressed: { player.skip(-10000) }
    Keys.onRightPressed: { player.skip(10000) }
    Keys.onUpPressed: player.volume = Math.min(100, player.volume + 5)
    Keys.onDownPressed: player.volume = Math.max(0, player.volume - 5)
    Keys.onReturnPressed: player.togglePlay()
    Keys.onEnterPressed: player.togglePlay()
    Keys.onEscapePressed: mp.backRequested()
}