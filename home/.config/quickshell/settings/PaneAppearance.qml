import QtQuick
import "T.js" as T

// macOS Tahoe Appearance pane. Light/Dark is GTK's color-scheme (Auto: a systemd timer, light 07-19) and the
// accent is GNOME's accent-color (it also colours this window); highlight = GTK text selection (gtk.css block);
// sidebar size = this app's sidebar; scroll bars = GTK overlay-scrolling and gtk-primary-button-warps-slider.
// Liquid Glass, icon & widget style and folder colour are left out: nothing on this system would follow them.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.appearance || null : null
    readonly property color accent: view ? view.accent : "#0a84ff"
    spacing: 18

    function set(k, v) { view.act(["appearance", k, v]) }
    function cap(s) { return s === "slate" ? "Graphite" : s.charAt(0).toUpperCase() + s.slice(1) }

    component Thumb: Item {   // a little window on a light or dark desktop
        property bool dark
        width: 68; height: 46
        Rectangle {
            anchors.fill: parent; radius: 5
            color: parent.dark ? "#2a2c33" : "#e6e8ee"
            Rectangle { x: 6; y: 6; width: parent.width * 0.55; height: parent.height - 12; radius: 3
                        color: parent.parent.dark ? "#3d4049" : "white" }
            Rectangle { x: 10; y: 10; width: 16; height: 3; radius: 1.5; color: pane.accent }
        }
    }

    component Radio: Row {   // one macOS radio button with its label
        id: rb
        property string label
        property bool checked
        signal picked()
        spacing: 7
        Rectangle {
            width: 16; height: 16; radius: 8
            anchors.verticalCenter: parent.verticalCenter
            color: rb.checked ? pane.accent : T.control
            border.width: rb.checked ? 0 : 1; border.color: Qt.rgba(1, 1, 1, 0.12)
            Rectangle { visible: rb.checked; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: "white" }
        }
        Text { text: rb.label; color: T.ink; font.family: T.font; font.pixelSize: 13
               anchors.verticalCenter: parent.verticalCenter }
        TapHandler { onTapped: rb.picked() }
    }

    Card {
        SRow {
            title: "Appearance"
            minHeight: 96
            Repeater {
                model: [["auto", "Auto"], ["light", "Light"], ["dark", "Dark"]]
                Column {
                    id: opt
                    required property var modelData
                    readonly property bool sel: pane.d && pane.d.scheme === modelData[0]
                    spacing: 5
                    Rectangle {
                        width: 68 + 8; height: 46 + 8; radius: 9
                        color: "transparent"
                        border.width: opt.sel ? 3 : 0
                        border.color: pane.accent
                        Item {
                            x: 4; y: 4; width: 68; height: 46
                            Thumb { visible: opt.modelData[0] !== "auto"; dark: opt.modelData[0] === "dark" }
                            Item {   // Auto: light on the left, dark on the right
                                visible: opt.modelData[0] === "auto"
                                width: 34; height: 46; clip: true
                                Thumb { dark: false }
                            }
                            Item {
                                visible: opt.modelData[0] === "auto"
                                x: 34; width: 34; height: 46; clip: true
                                Thumb { x: -34; dark: true }
                            }
                        }
                        MouseArea { anchors.fill: parent; onClicked: pane.set("scheme", opt.modelData[0]) }
                    }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: opt.modelData[1]
                           color: opt.sel ? T.ink : T.dim; font.family: T.font; font.pixelSize: 11 }
                }
            }
        }
        SRow {
            title: "Accent color"
            minHeight: 52
            Column {
                spacing: 4
                Row {
                    spacing: 7
                    Repeater {
                        model: pane.d ? pane.d.accents : []
                        Rectangle {
                            required property var modelData
                            width: 16; height: 16; radius: 8
                            color: T.accent(modelData)
                            border.width: 1; border.color: Qt.rgba(0, 0, 0, 0.25)
                            Rectangle { visible: pane.d && pane.d.accent === parent.modelData; anchors.centerIn: parent
                                        width: 6; height: 6; radius: 3; color: "white" }
                            MouseArea { anchors.fill: parent; anchors.margins: -2; onClicked: pane.set("accent", parent.modelData) }
                        }
                    }
                }
                Text {
                    anchors.right: parent.right
                    text: pane.d ? pane.cap(pane.d.accent) : ""
                    color: T.dim; font.family: T.font; font.pixelSize: 11
                }
            }
        }
        SRow {
            title: "Highlight color"
            PopUp {
                options: [{ label: "Accent Color", value: "accent" }].concat(
                    (pane.d ? pane.d.highlights : []).map(h => ({ label: pane.cap(h), value: h })))
                value: pane.d ? pane.d.highlight : "accent"
                onPicked: v => pane.set("highlight", v)
            }
        }
    }

    Card {
        SRow {
            title: "Sidebar icon size"
            PopUp {
                options: [{ label: "Small", value: "small" }, { label: "Medium", value: "medium" }, { label: "Large", value: "large" }]
                value: pane.d ? pane.d.sidebar : "medium"
                onPicked: v => pane.set("sidebar", v)
            }
        }
    }

    Card {
        SRow {
            title: "Show scroll bars"
            minHeight: 92
            Column {
                spacing: 8
                Repeater {
                    model: [["auto", "Automatically based on mouse or trackpad"], ["scrolling", "When scrolling"], ["always", "Always"]]
                    Radio { required property var modelData; label: modelData[1]
                            checked: pane.d && pane.d.scrollbars === modelData[0]; onPicked: pane.set("scrollbars", modelData[0]) }
                }
            }
        }
        SRow {
            title: "Click in the scroll bar to"
            minHeight: 68
            Column {
                spacing: 8
                Repeater {
                    model: [["page", "Jump to the next page"], ["spot", "Jump to the spot that's clicked"]]
                    Radio { required property var modelData; label: modelData[1]
                            checked: pane.d && pane.d.click === modelData[0]; onPicked: pane.set("click", modelData[0]) }
                }
            }
        }
    }
}
