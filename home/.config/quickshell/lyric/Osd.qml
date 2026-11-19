import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire

// Volume and brightness pill above the dock. Volume is watched in PipeWire;
// brightness is pushed by lyric-brightness (`qs -c lyric ipc call osd brightness N`).
PanelWindow {
    id: osd

    property string icon: "󰕾"
    property real value: 0
    // Volume goes to 200%, brightness to 100%; the bar fills relative to this.
    property real max: 1
    property bool muted: false

    anchors.bottom: true
    margins.bottom: 24
    implicitWidth: 260
    implicitHeight: 48
    color: "transparent"
    exclusiveZone: 0
    visible: hide.running
    WlrLayershell.namespace: "qs-lyric-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region {}

    function show(icon, value, muted, max) {
        osd.icon = icon;
        osd.max = max ?? 1;
        osd.value = Math.max(0, Math.min(osd.max, value));
        osd.muted = muted;
        hide.restart();
    }

    Timer { id: hide; interval: 1400 }

    readonly property PwNode sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [osd.sink] }

    // PipeWire reports the starting volume once it binds; that is not a change.
    property bool armed: false
    Timer { running: true; interval: 2000; onTriggered: osd.armed = true }

    function showVolume() {
        if (!armed || !sink?.audio) return;
        const v = sink.audio.volume, m = sink.audio.muted;
        show(m ? "󰖁" : v > 0.66 ? "󰕾" : v > 0.33 ? "󰖀" : "󰕿", v, m, 2);
    }
    Connections {
        target: osd.sink?.audio ?? null
        function onVolumeChanged() { osd.showVolume() }
        function onMutedChanged() { osd.showVolume() }
    }

    IpcHandler {
        target: "osd"
        function brightness(percent: int): void { osd.show("󰃠", percent / 100, false) }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.alpha(Theme.background, Theme.cardGlass)
        border.width: 1
        border.color: Theme.alpha(Theme.foreground, 0.12)

        Text {
            id: glyph
            anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter }
            text: osd.icon
            font { family: Theme.font; pixelSize: 18 }
            color: osd.muted ? Theme.dim : Theme.accent
        }

        Rectangle {
            id: track
            anchors { left: glyph.right; right: pct.left; margins: 14; verticalCenter: parent.verticalCenter }
            height: 6
            radius: 0
            color: Theme.alpha(Theme.foreground, 0.12)

            Rectangle {
                width: track.width * osd.value / osd.max
                height: parent.height
                radius: 0
                opacity: osd.muted ? 0.35 : 1
                Behavior on width { NumberAnimation { duration: 90 } }
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.red }
                    GradientStop { position: 1; color: Theme.blue }
                }
            }
        }

        Text {
            id: pct
            anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
            width: 34
            horizontalAlignment: Text.AlignRight
            text: Math.round(osd.value * 100)
            font { family: Theme.font; pixelSize: Theme.fontSize }
            color: Theme.dim
        }
    }
}
