import QtQuick
import "T.js" as T

// Tahoe pop-up button as System Settings draws it: the value and a small up/down chevron, no bezel
// until pressed. Clicking opens the shared Tahoe menu (MacMenuView) with the current item checked,
// laid over the button the way macOS opens pop-ups. The menu lives in SettingsView's overlay.
Item {
    id: pop
    property var options: []        // [{ label, value }]
    property var value
    property bool active: true
    signal picked(var value)

    readonly property int index: options.findIndex(o => o.value === value)
    readonly property string label: index >= 0 ? options[index].label : "—"
    width: t.implicitWidth + 30
    height: 24
    opacity: active ? 1 : 0.4

    function host() {
        for (let p = parent; p; p = p.parent)
            if (p.openMenu) return p;
        return null;
    }

    Rectangle {
        anchors.fill: parent
        radius: 7
        color: m.pressed ? Qt.rgba(1, 1, 1, 0.16) : m.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
    }
    Text {
        id: t
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        text: pop.label
        color: T.ink
        font.family: T.font
        font.pixelSize: 13
    }
    Canvas {   // chevron.up.chevron.down
        x: parent.width - 16
        anchors.verticalCenter: parent.verticalCenter
        width: 8
        height: 12
        onPaint: {
            const c = getContext("2d");
            c.reset();
            c.strokeStyle = Qt.rgba(1, 1, 1, 0.6);
            c.lineWidth = 1.4;
            c.lineCap = "round";
            c.lineJoin = "round";
            c.beginPath(); c.moveTo(1, 4.5); c.lineTo(4, 1.5); c.lineTo(7, 4.5); c.stroke();
            c.beginPath(); c.moveTo(1, 7.5); c.lineTo(4, 10.5); c.lineTo(7, 7.5); c.stroke();
        }
    }
    MouseArea {
        id: m
        anchors.fill: parent
        hoverEnabled: true
        enabled: pop.active && pop.options.length > 0
        onClicked: {
            const h = pop.host();
            if (h) h.openMenu(pop, pop.options.map((o, i) => ({ text: o.label, checked: i === pop.index })),
                              Math.max(0, pop.index), i => pop.picked(pop.options[i].value));
        }
    }
}
