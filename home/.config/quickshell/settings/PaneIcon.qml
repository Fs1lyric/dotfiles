import QtQuick
import "T.js" as T

// macOS settings icon: a white glyph on a coloured rounded square with a soft top-down sheen.
// source "appearance" draws the half-filled circle of the Appearance pane instead of an SVG.
Rectangle {
    id: tile
    property url source
    property color tint: "#8e8e93"
    property real size: 20
    width: size
    height: size
    radius: size * 0.24
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.lighter(tile.tint, 1.18) }
        GradientStop { position: 1; color: tile.tint }
    }
    border.width: Qt.colorEqual(tile.tint, "#1c1c1e") ? 1 : 0
    border.color: Qt.rgba(1, 1, 1, 0.16)

    readonly property bool special: source.toString().endsWith("appearance")
    Image {
        visible: !tile.special
        anchors.centerIn: parent
        width: tile.size * 0.64
        height: width
        sourceSize: Qt.size(width * 2, height * 2)
        source: tile.special ? "" : tile.source
        smooth: true
    }
    Item {   // Appearance: a white ring, left half filled
        visible: tile.special
        anchors.centerIn: parent
        width: tile.size * 0.6
        height: width
        Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border.width: Math.max(1, tile.size / 14); border.color: "white" }
        Item {
            width: parent.width / 2
            height: parent.height
            clip: true
            Rectangle { width: parent.height; height: parent.height; radius: width / 2; color: "white" }
        }
    }
}
