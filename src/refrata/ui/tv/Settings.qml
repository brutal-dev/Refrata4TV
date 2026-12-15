import QtQuick
import QtQuick.Layouts

// Frame 09 · Ajustes — placeholder. The full settings tabs/cards (10–15) land with slice S4.
Item {
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 48
        spacing: 12
        Text { text: "AJUSTES"; color: theme.accent; font.pixelSize: 20; font.weight: Font.Bold; font.letterSpacing: 2 }
        Text { text: "Ajustes"; color: theme.text; font.pixelSize: 56; font.weight: Font.Light; font.family: theme.displayFont }
        Text { text: "Tabs e cards (Geral, Reprodução, Som, Legendas, Biblioteca, Sistema, Sobre) chegam com a fatia S4."; color: theme.textDim; font.pixelSize: 22 }
        Item { Layout.fillHeight: true }
    }
}