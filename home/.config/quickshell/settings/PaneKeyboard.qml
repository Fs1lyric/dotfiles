import QtQuick
import "T.js" as T

// Hyprland input:repeat_rate / repeat_delay, on macOS's tick scales.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.keyboard || null : null
    readonly property var rates: [2, 5, 10, 15, 20, 30, 40, 60]          // keys per second, slow -> fast
    readonly property var delays: [1000, 800, 600, 450, 350, 250, 180]   // ms, long -> short
    function nearest(list, v) {
        let best = 0;
        list.forEach((x, i) => { if (Math.abs(x - v) < Math.abs(list[best] - v)) best = i; });
        return best;
    }
    spacing: 18

    Card {
        SRow {
            title: "Key repeat rate"
            minHeight: 58
            MSlider { width: 230; from: 0; to: pane.rates.length - 1; stepSize: 1; ticks: pane.rates.length
                      leftLabel: "Slow"; rightLabel: "Fast"; accent: view ? view.accent : "#0a84ff"
                      value: pane.d ? pane.nearest(pane.rates, pane.d.rate) : 6
                      onReleased: v => view.act(["keyboard", "rate", String(pane.rates[Math.round(v)])]) }
        }
        SRow {
            title: "Delay until repeat"
            minHeight: 58
            MSlider { width: 230; from: 0; to: pane.delays.length - 1; stepSize: 1; ticks: pane.delays.length
                      leftLabel: "Long"; rightLabel: "Short"; accent: view ? view.accent : "#0a84ff"
                      value: pane.d ? pane.nearest(pane.delays, pane.d.delay) : 5
                      onReleased: v => view.act(["keyboard", "delay", String(pane.delays[Math.round(v)])]) }
        }
    }
    Card {
        SRow {
            title: "Keyboard Shortcuts"
            subtitle: "Change, turn off or add the shortcuts for apps, windows and the desktop."
            chevron: true
            onClicked: view.go("shortcuts")
        }
    }
    Card {
        header: "Text Input"
        SRow {
            title: "Input Sources"
            subtitle: pane.d && pane.d.layouts.length > 1 ? "Switch with both Shift keys or your layout shortcut" : ""
            Row {
                spacing: 6
                Repeater {
                    model: pane.d ? pane.d.layouts : []
                    Rectangle {   // one layout chip, × removes it (never the last)
                        required property var modelData
                        height: 24; radius: 12; width: chip.implicitWidth + (pane.d.layouts.length > 1 ? 34 : 20)
                        color: T.control
                        Text { id: chip; x: 10; anchors.verticalCenter: parent.verticalCenter
                               text: parent.modelData.toUpperCase(); color: T.ink; font.family: T.font; font.pixelSize: 12
                               font.weight: Font.DemiBold }
                        Text { visible: pane.d.layouts.length > 1; anchors.right: parent.right; anchors.rightMargin: 9
                               anchors.verticalCenter: parent.verticalCenter; text: "×"; color: T.dim; font.pixelSize: 14
                               MouseArea { anchors.fill: parent; anchors.margins: -4
                                           onClicked: view.act(["keyboard", "layouts", pane.d.layouts.filter(l => l !== chip.text.toLowerCase()).join(",")]) } }
                    }
                }
                Rectangle {   // "+": add a layout from the full list
                    id: addLayout
                    width: 24; height: 24; radius: 12
                    color: addM.pressed ? Qt.rgba(1, 1, 1, 0.24) : T.control
                    Text { anchors.centerIn: parent; text: "+"; color: T.ink; font.family: T.font; font.pixelSize: 15 }
                    MouseArea {
                        id: addM
                        anchors.fill: parent
                        onClicked: {
                            const left = pane.d.allLayouts.filter(l => pane.d.layouts.indexOf(l) < 0);
                            let h = addLayout.parent; while (h && !h.openMenu) h = h.parent;
                            if (h) h.openMenu(addLayout, left.map(l => ({ text: l.toUpperCase(), checked: false })), 0,
                                              i => view.act(["keyboard", "layouts", pane.d.layouts.concat([left[i]]).join(",")]));
                        }
                    }
                }
            }
        }
        SRow {
            title: "Caps Lock key"
            PopUp {
                options: [{ label: "Caps Lock", value: "default" }, { label: "Escape", value: "escape" },
                          { label: "Control", value: "ctrl" }, { label: "Super", value: "super" },
                          { label: "Compose", value: "compose" }, { label: "No Action", value: "off" }]
                value: pane.d ? pane.d.capslock : "default"
                onPicked: v => view.act(["keyboard", "capslock", v])
            }
        }
        SRow {
            title: "Turn on Num Lock at login"
            Toggle { checked: !!(pane.d && pane.d.numlock); accent: view ? view.accent : "#0a84ff"
                     onToggled: on => view.act(["keyboard", "numlock", on ? "on" : "off"]) }
        }
    }
}
