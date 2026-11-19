import QtQuick
import "T.js" as T

// One row of a Card: optional coloured icon, title (+ subtitle), and controls on the right.
// The separator above it is drawn unless it is the card's first row.
Item {
    id: row
    property string title
    property string subtitle: ""
    property url icon
    property color iconColor: "#8e8e93"
    property bool chevron: false
    property bool clickable: chevron
    property bool dimmed: false
    property real minHeight: 40
    default property alias trailing: right.data
    signal clicked()

    width: parent ? parent.width : 400
    height: Math.max(minHeight, texts.implicitHeight + 18, right.implicitHeight + 14)

    Rectangle {
        visible: !row.Positioner.isFirstItem
        x: row.icon.toString() ? 46 : 14
        width: parent.width - x - 14
        height: 1
        color: T.sep
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: 11
        visible: press.pressed && row.clickable
        color: Qt.rgba(1, 1, 1, 0.05)
    }
    PaneIcon {
        id: ic
        visible: row.icon.toString() !== ""
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        size: 22
        source: row.icon
        tint: row.iconColor
    }
    Column {
        id: texts
        x: ic.visible ? 46 : 14
        width: right.x - x - 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        Text {
            width: parent.width
            text: row.title
            elide: Text.ElideRight
            color: row.dimmed ? T.faint : T.ink
            font.family: T.font
            font.pixelSize: 13
        }
        Text {
            visible: row.subtitle !== ""
            width: parent.width
            text: row.subtitle
            wrapMode: Text.Wrap
            maximumLineCount: 3
            color: T.dim
            font.family: T.font
            font.pixelSize: 11
        }
    }
    MouseArea {
        id: press
        anchors.fill: parent
        enabled: row.clickable
        onClicked: row.clicked()
    }
    Row {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: row.chevron ? 30 : 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
    }
    Text {
        visible: row.chevron
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: "›"
        color: T.dim
        font.family: T.font
        font.pixelSize: 20
    }
}
