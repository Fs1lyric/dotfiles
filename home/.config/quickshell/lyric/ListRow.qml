import QtQuick
import QtQuick.Layouts

// A row in an expanded list (networks, devices, outputs). The whole row is the button.
// Same as a launcher row: faint fill on hover, a 2px white bar on the active one.
Rectangle {
    id: row

    property string icon
    property string label
    property string detail: ""
    property bool active: false
    property bool busy: false
    signal clicked()

    implicitHeight: 38
    color: Theme.alpha(Theme.foreground, area.containsMouse ? 0.07 : 0)
    Behavior on color { ColorAnimation { duration: 90 } }

    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: row.clicked() }

    Rectangle { width: 2; height: parent.height; color: Theme.foreground; visible: row.active }

    RowLayout {
        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
        spacing: 12
        Text {
            Layout.preferredWidth: 18
            text: row.icon
            font { family: Theme.font; pixelSize: 15 }
            color: Theme.alpha(Theme.foreground, row.active ? 1 : 0.5)
        }
        Text {
            Layout.fillWidth: true
            text: row.label
            elide: Text.ElideRight
            font { family: "Quicksand"; pixelSize: 13; weight: Font.Medium }
            color: Theme.alpha(Theme.foreground, row.active ? 1 : 0.75)
        }
        Text {
            visible: text !== ""
            text: row.busy ? "..." : row.detail.toLowerCase()
            font { family: Theme.font; pixelSize: 10 }
            color: Theme.alpha(Theme.foreground, row.active ? 0.85 : Theme.hint)
        }
    }
}
