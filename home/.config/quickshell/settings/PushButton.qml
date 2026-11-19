import QtQuick
import "T.js" as T

// Tahoe push button: a 24 px capsule; primary ones are filled with the accent.
Rectangle {
    id: b
    property string label
    property bool primary: false
    property color accent: "#0a84ff"
    signal clicked()
    height: 24
    width: Math.max(64, t.implicitWidth + 26)
    radius: 12
    color: primary ? (m.pressed ? Qt.darker(accent, 1.2) : accent) : (m.pressed ? Qt.rgba(1, 1, 1, 0.24) : T.control)
    Text {
        id: t
        anchors.centerIn: parent
        text: b.label
        color: "white"
        font.family: T.font
        font.pixelSize: 13
    }
    MouseArea { id: m; anchors.fill: parent; onClicked: b.clicked() }
}
