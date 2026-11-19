import QtQuick
import QtQuick.Layouts

// Quick-settings toggle: click the body to toggle, the chevron (if any) to expand.
// Square outlined box; on = bright outline and full-white text, off = faint outline, dimmed.
Rectangle {
    id: tile

    property string icon
    property string label
    property string detail: ""
    property bool active: false
    property bool expandable: false
    property bool expanded: false
    signal toggled()
    signal expandToggled()

    implicitHeight: 56
    color: Theme.alpha(Theme.foreground, body.containsMouse ? 0.06 : active ? 0.03 : 0)
    border.width: 1
    border.color: Theme.alpha(Theme.foreground, active || expanded ? 0.85 : Theme.outline)
    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on border.color { ColorAnimation { duration: 120 } }

    MouseArea { id: body; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tile.toggled() }

    RowLayout {
        anchors { fill: parent; leftMargin: 14; rightMargin: tile.expandable ? 0 : 14 }
        spacing: 12

        Text {
            text: tile.icon
            font { family: Theme.font; pixelSize: 18 }
            color: Theme.alpha(Theme.foreground, tile.active ? 1 : 0.4)
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Text {
                Layout.fillWidth: true
                text: tile.label
                elide: Text.ElideRight
                font { family: "Quicksand"; pixelSize: 13; weight: Font.Medium }
                color: Theme.alpha(Theme.foreground, tile.active ? 1 : 0.65)
            }
            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: tile.detail.toLowerCase()
                elide: Text.ElideRight
                font { family: Theme.font; pixelSize: 10 }
                color: Theme.alpha(Theme.foreground, Theme.hint)
            }
        }
        Rectangle {
            visible: tile.expandable
            Layout.preferredWidth: 30
            Layout.fillHeight: true
            color: Theme.alpha(Theme.foreground, chevron.containsMouse ? 0.1 : 0)
            Rectangle { width: 1; height: parent.height - 20; anchors.verticalCenter: parent.verticalCenter
                        color: Theme.alpha(Theme.foreground, Theme.outline) }
            Text {
                anchors.centerIn: parent
                text: tile.expanded ? "󰅀" : "󰅂"
                font { family: Theme.font; pixelSize: 14 }
                color: Theme.alpha(Theme.foreground, chevron.containsMouse ? 1 : Theme.hint)
            }
            MouseArea { id: chevron; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tile.expandToggled() }
        }
    }
}
