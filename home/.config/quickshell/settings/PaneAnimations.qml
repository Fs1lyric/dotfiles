import QtQuick
import "T.js" as T

// Hyprland animation speed for every window/workspace animation (a block at the end of hypr/looknfeel.lua that
// rescales each hl.animation), or none at all. The preview plays the window pop-in at the chosen speed.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.animations || null : null
    readonly property color accent: view ? view.accent : "#0a84ff"
    readonly property var speeds: d ? d.speeds : [0.5, 0.75, 1, 1.5, 2, 3]
    readonly property real speed: d ? d.speed : 1
    readonly property bool on: d ? d.enabled : true
    readonly property var names: ({ "0.5": "Slowest", "0.75": "Slower", "1": "Default", "1.5": "Faster", "2": "Fast", "3": "Fastest" })
    spacing: 18

    // ---- preview: a window popping in and a space sliding over, on loop --------------------------------
    Rectangle {
        width: pane.width
        height: 168
        radius: 12
        clip: true
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#1b2f6b" }
            GradientStop { position: 0.55; color: "#5a3a9a" }
            GradientStop { position: 1; color: "#c2577f" }
        }
        border.width: 1
        border.color: T.cardBorder
        Item {
            id: space
            width: parent.width; height: parent.height
            Rectangle {   // the window
                id: win
                width: 150; height: 96; radius: 10
                anchors.centerIn: parent
                color: "#2c2c2e"
                border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.14)
                Row { x: 10; y: 9; spacing: 6
                      Repeater { model: ["#ff5f57", "#febc2e", "#28c840"]
                                 Rectangle { required property var modelData; width: 9; height: 9; radius: 4.5; color: modelData } } }
                Rectangle { x: 10; y: 30; width: 90; height: 7; radius: 3.5; color: Qt.rgba(1, 1, 1, 0.16) }
                Rectangle { x: 10; y: 44; width: 120; height: 7; radius: 3.5; color: Qt.rgba(1, 1, 1, 0.1) }
                Rectangle { x: 10; y: 58; width: 70; height: 7; radius: 3.5; color: Qt.rgba(1, 1, 1, 0.1) }
            }
        }
        SequentialAnimation {
            running: pane.on && pane.visible
            loops: Animation.Infinite
            readonly property real k: 1 / pane.speed
            ParallelAnimation {
                NumberAnimation { target: win; property: "scale"; from: 0.9; to: 1; duration: 240 * parent.k; easing.type: Easing.OutQuint }
                NumberAnimation { target: win; property: "opacity"; from: 0; to: 1; duration: 170 * parent.k }
            }
            PauseAnimation { duration: 900 }
            NumberAnimation { target: space; property: "x"; from: 0; to: -pane.width; duration: 400 * parent.k; easing.type: Easing.OutCubic }
            PropertyAction { target: space; property: "x"; value: pane.width }
            NumberAnimation { target: space; property: "x"; to: 0; duration: 400 * parent.k; easing.type: Easing.OutCubic }
            PauseAnimation { duration: 700 }
            NumberAnimation { target: win; property: "opacity"; to: 0; duration: 120 * parent.k }
            PauseAnimation { duration: 300 }
        }
        Text {
            anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 10
            text: pane.on ? pane.names[String(pane.speed)] || (pane.speed + "×") : "Animations off"
            color: Qt.rgba(1, 1, 1, 0.7); font.family: T.font; font.pixelSize: 11; font.weight: Font.DemiBold
        }
    }

    Card {
        SRow {
            title: "Animations"
            subtitle: "Windows open, close and move with motion; spaces slide."
            Toggle { checked: pane.on; accent: pane.accent
                     onToggled: on => view.act(["animations", "enabled", on ? "on" : "off"]) }
        }
        SRow {
            title: "Speed"
            minHeight: 58
            dimmed: !pane.on
            MSlider {
                width: 230
                opacity: pane.on ? 1 : 0.4
                enabled: pane.on
                from: 0; to: pane.speeds.length - 1; stepSize: 1; ticks: pane.speeds.length
                leftLabel: "Slower"; rightLabel: "Faster"; accent: pane.accent
                value: Math.max(0, pane.speeds.indexOf(pane.speed))
                onReleased: v => view.act(["animations", "speed", String(pane.speeds[Math.round(v)])])
            }
        }
    }
    Card {
        footer: "Hyprland reloads its config when you change these, so the new speed applies to the next animation."
        SRow {
            title: "Reset to Default"
            PushButton { label: "Reset"; onClicked: view.act(["animations", "reset", "all"]) }
        }
    }
}
