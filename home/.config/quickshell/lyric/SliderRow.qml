import QtQuick
import QtQuick.Layouts

// Icon, draggable bar and percentage. `value` is 0..max (max 2 = 200% volume); `moved` fires while dragging.
// Clicking the icon fires `iconClicked` (mute). A 2px line with a white fill; the tick shows on hover.
RowLayout {
    id: row

    property string icon
    property real value: 0
    property real max: 1
    property bool dimmed: false
    signal moved(real value)
    signal iconClicked()

    spacing: 12

    Text {
        Layout.preferredWidth: 22
        text: row.icon
        font { family: Theme.font; pixelSize: 18 }
        color: Theme.alpha(Theme.foreground, iconArea.containsMouse || !row.dimmed ? 1 : 0.4)
        MouseArea { id: iconArea; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; onClicked: row.iconClicked() }
    }

    Item {
        Layout.fillWidth: true
        implicitHeight: 22

        Rectangle {
            id: track
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
            height: 2
            color: Theme.alpha(Theme.foreground, 0.14)

            Rectangle {
                width: Math.max(height, track.width * Math.min(1, row.value / row.max))
                height: parent.height
                color: Theme.alpha(Theme.foreground, row.dimmed ? 0.35 : 1)
            }
        }
        Rectangle {
            x: track.width * Math.min(1, row.value / row.max) - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 2; height: 12
            color: Theme.foreground
            visible: drag.containsMouse || drag.pressed
        }
        MouseArea {
            id: drag
            anchors.fill: parent
            hoverEnabled: true
            function set(x) { row.moved(Math.max(0, Math.min(1, x / width)) * row.max) }
            onPressed: mouse => set(mouse.x)
            onPositionChanged: mouse => { if (pressed) set(mouse.x) }
            onWheel: wheel => row.moved(Math.max(0, Math.min(row.max, row.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
        }
    }

    Text {
        Layout.preferredWidth: 34
        horizontalAlignment: Text.AlignRight
        text: Math.round(row.value * 100)
        font { family: Theme.font; pixelSize: 11 }
        color: Theme.alpha(Theme.foreground, Theme.hint)
    }
}
