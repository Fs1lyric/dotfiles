import QtQuick
import "T.js" as T

// macOS slider: 4 px track, accent fill, 20 px white knob; optional tick marks and end labels.
// moved() fires while dragging (the caller throttles), released() once at the end.
Column {
    id: s
    property real from: 0
    property real to: 1
    property real value: 0
    property real stepSize: 0
    property int ticks: 0
    property string leftLabel: ""
    property string rightLabel: ""
    property color accent: "#0a84ff"
    signal moved(real value)
    signal released(real value)
    width: 220
    spacing: 3

    property real shown: value
    onValueChanged: if (!drag.pressed) shown = value

    function snap(v) {
        v = Math.min(to, Math.max(from, v));
        return stepSize > 0 ? from + Math.round((v - from) / stepSize) * stepSize : v;
    }
    readonly property real frac: to > from ? (shown - from) / (to - from) : 0

    Item {
        width: s.width
        height: 20
        Rectangle {
            id: track
            x: 10
            width: parent.width - 20
            height: 4
            radius: 2
            anchors.verticalCenter: parent.verticalCenter
            color: Qt.rgba(1, 1, 1, 0.15)
            Rectangle { width: parent.width * s.frac; height: parent.height; radius: 2; color: s.accent }
        }
        Repeater {
            model: s.ticks
            Rectangle {
                required property int index
                x: 10 + track.width * index / Math.max(1, s.ticks - 1) - 0.5
                y: 15
                width: 1
                height: 4
                color: Qt.rgba(1, 1, 1, 0.3)
            }
        }
        Rectangle {
            x: track.x + track.width * s.frac - 10
            width: 20
            height: 20
            radius: 10
            color: drag.pressed ? "#d0d0d0" : "#ececec"
            border.width: 1
            border.color: Qt.rgba(0, 0, 0, 0.25)
        }
        MouseArea {
            id: drag
            anchors.fill: parent
            preventStealing: true
            function at(mx) { return s.snap(s.from + (mx - track.x) / track.width * (s.to - s.from)) }
            onPressed: e => { s.shown = at(e.x); s.moved(s.shown) }
            onPositionChanged: e => { if (pressed) { s.shown = at(e.x); s.moved(s.shown) } }
            onReleased: s.released(s.shown)
        }
    }
    Item {
        visible: s.leftLabel !== "" || s.rightLabel !== ""
        width: s.width
        height: 13
        Text { text: s.leftLabel; color: T.dim; font.family: T.font; font.pixelSize: 10 }
        Text { anchors.right: parent.right; text: s.rightLabel; color: T.dim; font.family: T.font; font.pixelSize: 10 }
    }
}
