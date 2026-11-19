import QtQuick
import "T.js" as T

// A grouped inset box: rows stacked inside a 12 px rounded card, with an optional bold header above.
Column {
    id: card
    property string header: ""
    property string footer: ""
    default property alias rows: box.data
    spacing: 7
    width: parent ? parent.width : 400

    Text {
        visible: card.header !== ""
        x: 2
        text: card.header
        color: T.ink
        font.family: T.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }
    Rectangle {
        width: card.width
        height: box.implicitHeight
        radius: 12
        color: T.card
        border.width: 1
        border.color: T.cardBorder
        Column { id: box; width: parent.width }
    }
    Text {
        visible: card.footer !== ""
        width: card.width - 4
        x: 2
        text: card.footer
        wrapMode: Text.Wrap
        color: T.dim
        font.family: T.font
        font.pixelSize: 11
    }
}
