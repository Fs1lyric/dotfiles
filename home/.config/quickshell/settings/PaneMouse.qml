import QtQuick
import "T.js" as T

// Hyprland input:sensitivity / natural_scroll / accel_profile.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.mouse || null : null
    readonly property color accent: view ? view.accent : "#0a84ff"
    readonly property var scrolls: [0.25, 0.5, 0.75, 1, 1.5, 2, 3, 4]
    function nearest(v) {
        let b = 0;
        scrolls.forEach((x, i) => { if (Math.abs(x - v) < Math.abs(scrolls[b] - v)) b = i; });
        return b;
    }
    spacing: 18

    Card {
        SRow {
            title: "Tracking speed"
            minHeight: 58
            MSlider { width: 230; from: -1; to: 1; stepSize: 0.2; ticks: 11; leftLabel: "Slow"; rightLabel: "Fast"
                      accent: pane.accent; value: pane.d ? pane.d.speed : 0
                      onReleased: v => view.act(["mouse", "speed", v.toFixed(2)]) }
        }
        SRow {
            title: "Natural scrolling"
            subtitle: "Content tracks finger movement"
            Toggle { checked: !!(pane.d && pane.d.natural); accent: pane.accent
                     onToggled: on => view.act(["mouse", "natural", on ? "on" : "off"]) }
        }
    }
    Card {
        SRow {
            title: "Scrolling speed"
            minHeight: 58
            MSlider { width: 230; from: 0; to: pane.scrolls.length - 1; stepSize: 1; ticks: pane.scrolls.length
                      leftLabel: "Slow"; rightLabel: "Fast"; accent: pane.accent
                      value: pane.d ? pane.nearest(pane.d.scroll) : 3
                      onReleased: v => view.act(["mouse", "scroll", String(pane.scrolls[Math.round(v)])]) }
        }
        SRow {
            title: "Primary mouse button"
            PopUp { options: [{ label: "Left", value: false }, { label: "Right", value: true }]
                    value: !!(pane.d && pane.d.lefthanded)
                    onPicked: v => view.act(["mouse", "lefthanded", v ? "on" : "off"]) }
        }
    }
    Card {
        header: "Advanced"
        SRow {
            title: "Pointer acceleration"
            subtitle: "The pointer moves farther when you move the mouse faster."
            Toggle { checked: !!(pane.d && pane.d.acceleration); accent: pane.accent
                     onToggled: on => view.act(["mouse", "acceleration", on ? "on" : "off"]) }
        }
    }
}
