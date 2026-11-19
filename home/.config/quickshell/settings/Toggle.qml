import QtQuick
import "T.js" as T

// macOS switch: 32 x 18, accent when on, white knob.
Item {
    id: sw
    property bool checked
    property color accent: "#0a84ff"
    property bool enabled_: true
    signal toggled(bool on)
    width: 32
    height: 18
    opacity: enabled_ ? 1 : 0.4
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: sw.checked ? sw.accent : Qt.rgba(1, 1, 1, 0.16)
        Behavior on color { ColorAnimation { duration: 120 } }
    }
    Rectangle {
        width: 16
        height: 16
        radius: 8
        y: 1
        x: sw.checked ? sw.width - width - 1 : 1
        color: "#f2f2f2"
        Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    }
    MouseArea { anchors.fill: parent; anchors.margins: -4; enabled: sw.enabled_; onClicked: sw.toggled(!sw.checked) }
}
