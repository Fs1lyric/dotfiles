import QtQuick
import "T.js" as T

// The card at the top of a Tahoe settings pane: big icon, bold title, one-paragraph description.
Rectangle {
    id: hero
    property url icon
    property color tint
    property string title
    property string text
    width: parent ? parent.width : 400
    height: col.implicitHeight + 36
    radius: 12
    color: T.card
    border.width: 1
    border.color: T.cardBorder
    Column {
        id: col
        anchors.centerIn: parent
        width: parent.width - 60
        spacing: 6
        PaneIcon { anchors.horizontalCenter: parent.horizontalCenter; size: 52; source: hero.icon; tint: hero.tint }
        Item { width: 1; height: 2 }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: hero.title
            color: T.ink
            font.family: T.font
            font.pixelSize: 17
            font.weight: Font.Bold
        }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: hero.text
            color: T.dim
            font.family: T.font
            font.pixelSize: 12
            lineHeight: 1.1
        }
    }
}
