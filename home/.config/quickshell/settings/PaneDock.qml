import QtQuick
import "T.js" as T

Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.dock || null : null
    readonly property color accent: view ? view.accent : "#0a84ff"
    readonly property var kinds: [["browser", "Default web browser"], ["email", "Email"], ["files", "Files"],
        ["terminal", "Terminal"], ["editor", "Text editor"], ["images", "Images"], ["pdf", "PDF documents"],
        ["video", "Video"], ["music", "Music"]]
    spacing: 18

    Card {
        header: "Dock"
        SRow {
            title: "Size"
            minHeight: 58
            MSlider {
                width: 220
                accent: pane.accent
                from: pane.d ? pane.d.sizeRange[0] : 32
                to: pane.d ? pane.d.sizeRange[1] : 96
                value: pane.d ? pane.d.size : 48
                leftLabel: "Small"; rightLabel: "Large"
                onReleased: v => view.act(["dock", "size", String(Math.round(v))])
            }
        }
        SRow {
            title: "Magnification"
            minHeight: 58
            MSlider {   // Off at the far left, then the magnified size up to 128 px
                width: 220
                accent: pane.accent
                readonly property int lo: pane.d ? pane.d.size : 48
                from: 0; to: 1
                value: pane.d && pane.d.magnify ? Math.max(0.02, (pane.d.magnifySize - lo) / (128 - lo)) : 0
                leftLabel: "Off"; rightLabel: "Large"
                onReleased: v => view.act(["dock", "magnification", String(v < 0.02 ? 0 : Math.round(lo + v * (128 - lo)))])
            }
        }
        SRow {
            title: "Minimize animation"
            minHeight: 58
            MSlider {   // How long the genie minimize/restore takes, in ms (left = quick, right = slow)
                width: 220
                accent: pane.accent
                from: pane.d ? pane.d.minimizeMsRange[0] : 120
                to: pane.d ? pane.d.minimizeMsRange[1] : 1200
                value: pane.d ? pane.d.minimizeMs : 620
                leftLabel: "Fast"; rightLabel: "Slow"
                onReleased: v => view.act(["dock", "minimize-speed", String(Math.round(v))])
            }
        }
        SRow {
            title: "Position on screen"
            PopUp {
                options: [{ label: "Left", value: "left" }, { label: "Bottom", value: "bottom" }, { label: "Right", value: "right" }]
                value: pane.d ? pane.d.position : "bottom"
                onPicked: v => view.act(["dock", "position", v])
            }
        }
        SRow {
            title: "Automatically hide and show the Dock"
            Toggle { checked: !!(pane.d && pane.d.autohide); accent: pane.accent
                     onToggled: on => view.act(["dock", "autohide", on ? "on" : "off"]) }
        }
        SRow {
            title: "Show indicators for open applications"
            Toggle { checked: !!(pane.d && pane.d.indicators); accent: pane.accent
                     onToggled: on => view.act(["dock", "indicators", on ? "on" : "off"]) }
        }
    }
    Card {
        header: "Windows"
        SRow {
            title: "Tiled windows have margins"
            Toggle { checked: !!(pane.d && pane.d.margins); accent: pane.accent
                     onToggled: on => view.act(["dock", "margins", on ? "on" : "off"]) }
        }
    }
    Card {
        header: "Default Apps"
        Repeater {
            model: pane.kinds
            SRow {
                id: r
                required property var modelData
                readonly property var row: pane.d ? pane.d.defaults[modelData[0]] : null
                title: modelData[1]
                PopUp {
                    options: r.row ? r.row.options.map(o => ({ label: o.name, value: o.id })) : []
                    value: r.row ? r.row.current : ""
                    onPicked: v => view.act(["dock", "default", r.modelData[0], v])
                }
            }
        }
    }
}
