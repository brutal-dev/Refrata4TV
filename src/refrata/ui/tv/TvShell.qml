import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

// Refrata4TV — Android TV shell (S1 increment). Runs on desktop via tvshell.py until the
// S0.1 Qt-for-Android toolchain exists; the keyboard stands in for the D-pad
// (arrows navigate, Enter/OK selects, Esc/Back leaves). 10-foot UI: type >=24px,
// targets >=56px, dark-only tokens from the `theme` context (ADR-0002 / RN-04).
Controls.ApplicationWindow {
    id: win
    width: 1920
    height: 1080
    visible: true
    title: "Refrata4TV — TV shell (desktop harness · keyboard = D-pad)"
    color: theme.bg

    readonly property var tabs: ["Início", "Vídeos", "Músicas", "Filas", "Streams", "Histórico", "Ajustes"]
    property int tab: 0

    // Placeholder rows per tab until the real content slices (S2–S4) land.
    function cardsFor(_t) {
        return ["Card A", "Card B", "Card C", "Card D", "Card E", "Card F"];
    }

    function leave() {
        if (win.tab === 0) Qt.quit();   // Back on the first tab leaves (design frames 02–08)
        else win.tab = 0;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ---- Top bar (replaces the desktop Sidebar; design frames 02–08) ----
        Rectangle {
            Layout.fillWidth: true
            height: 96
            color: theme.bgAlt

            RowLayout {
                id: tabRow
                anchors.left: parent.left
                anchors.leftMargin: 48
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Repeater {
                    id: tabRep
                    model: win.tabs
                    delegate: Rectangle {
                        required property int index
                        required property string modelData
                        height: 64
                        width: tabLabel.implicitWidth + 40
                        radius: 12
                        color: "transparent"
                        focus: true
                        scale: activeFocus ? 1.03 : 1.0
                        Behavior on scale { NumberAnimation { duration: 90 } }

                        Text {
                            id: tabLabel
                            anchors.centerIn: parent
                            text: modelData
                            color: (win.tab === index || activeFocus) ? theme.text : theme.textDim
                            font.pixelSize: 24
                            font.weight: Font.DemiBold
                            font.family: theme.textFont
                        }
                        // active-tab indicator (accent underline)
                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 2
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 32
                            height: 4
                            radius: 2
                            color: theme.accent
                            visible: win.tab === index
                        }
                        // focus ring (3px accent, design focus model)
                        Rectangle {
                            anchors.fill: parent
                            radius: 12
                            color: "transparent"
                            border.width: activeFocus ? 3 : 0
                            border.color: theme.accent
                        }

                        Keys.onLeftPressed: if (index > 0) tabRep.itemAt(index - 1).forceActiveFocus()
                        Keys.onRightPressed: if (index < win.tabs.length - 1) tabRep.itemAt(index + 1).forceActiveFocus()
                        Keys.onDownPressed: grid.forceActiveFocus()
                        Keys.onReturnPressed: win.tab = index
                        Keys.onEnterPressed: win.tab = index
                        Keys.onEscapePressed: win.leave()
                    }
                }
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 48
                anchors.verticalCenter: parent.verticalCenter
                text: "Refrata4TV"
                color: theme.accent
                font.pixelSize: 28
                font.weight: Font.Bold
                font.family: theme.displayFont
            }
        }

        // ---- Content grid (focusable cards demonstrate focus ring + scale + >=56px) ----
        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            focus: true
            keyNavigationEnabled: true
            cellWidth: 320
            cellHeight: 200
            topMargin: 48
            bottomMargin: 96
            leftMargin: 48
            rightMargin: 48
            model: win.cardsFor(win.tab)
            clip: true

            Keys.onUpPressed: if (currentIndex < 7) tabRep.itemAt(win.tab).forceActiveFocus()
            Keys.onEscapePressed: win.leave()

            delegate: Rectangle {
                required property int index
                required property string modelData
                width: grid.cellWidth - 24
                height: grid.cellHeight - 24
                radius: 16
                color: theme.surface
                scale: activeFocus ? 1.03 : 1.0
                Behavior on scale { NumberAnimation { duration: 90 } }
                border.width: activeFocus ? 3 : 0
                border.color: theme.accent

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: modelData
                        color: theme.text
                        font.pixelSize: 28
                        font.family: theme.displayFont
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: win.tabs[win.tab] + " · placeholder (S2–S4)"
                        color: theme.textFaint
                        font.pixelSize: 20
                        font.family: theme.textFont
                    }
                }

                Keys.onReturnPressed: toast.show("Selecionado: " + modelData)
                Keys.onEnterPressed: toast.show("Selecionado: " + modelData)
            }
        }
    }

    // ---- Toast (selection feedback) ----
    Rectangle {
        id: toast
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter
        width: toastLabel.implicitWidth + 48
        height: 56
        radius: 28
        color: theme.glassStrong
        border.width: 1
        border.color: theme.strokeStrong
        visible: false
        opacity: 0

        property alias text: toastLabel.text
        function show(msg) {
            toastLabel.text = msg;
            toast.visible = true;
            toast.opacity = 1;
            hideTimer.restart();
        }
        Timer {
            id: hideTimer
            interval: 1600
            onTriggered: { toast.opacity = 0; toast.visible = false; }
        }

        Text {
            id: toastLabel
            anchors.centerIn: parent
            color: theme.text
            font.pixelSize: 22
            font.family: theme.textFont
        }
    }
}