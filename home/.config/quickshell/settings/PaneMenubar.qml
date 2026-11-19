import QtQuick
import "T.js" as T

// System Settings > Menu Bar: which extra items the top bar shows, in what order, plus custom items
// (an icon that runs a command, optionally showing a command's output) and the clock format.
// Writes ~/.local/state/lyric/menubar.json through lyric-settings-data; Bar.qml watches that file.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.menubar || null : null
    readonly property color accent: view ? view.accent : "#0a84ff"
    readonly property var items: d ? d.items : []
    readonly property bool hasWeather: items.some(i => i.id === "weather")
    readonly property bool hasAi: items.some(i => i.id === "ai")
    readonly property var tints: ({ ai: "#5e5ce6", cpu: "#30b94d", memory: "#30b94d", nowplaying: "#ff2d55",
                                    vpn: "#0a84ff", caffeine: "#ff9f0a", weather: "#32ade6" })
    readonly property var samples: ({ ai: "33%", cpu: "6%", memory: "74%", weather: "15°", nowplaying: "Song" })
    function act(args) { view.act(["menubar"].concat(args)) }
    function iconOf(it) { return T.icon(it.icon) }
    function tintOf(it) { return it.custom ? "#636366" : (tints[it.id] || "#8e8e93") }
    function level(p) { return p >= 85 ? "#ff453a" : p >= 60 ? "#ffd60a" : "#30d158" }
    spacing: 18

    // ---- header: what the bar will look like -------------------------------------------------
    Rectangle {
        width: pane.width
        height: 118
        radius: 12
        clip: true
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#1b2a4a" }
            GradientStop { position: 0.55; color: "#3a2a5c" }
            GradientStop { position: 1; color: "#5c2a4a" }
        }
        border.width: 1
        border.color: T.cardBorder

        Rectangle {   // the bar strip
            x: 0; y: 0
            width: parent.width
            height: 26
            color: Qt.rgba(0, 0, 0, 0.28)
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14
                Repeater {
                    model: pane.items.filter(i => i.shown)
                    Row {
                        required property var modelData
                        spacing: 4
                        anchors.verticalCenter: parent.verticalCenter
                        Image { width: 14; height: 14; sourceSize: Qt.size(28, 28); source: pane.iconOf(modelData)
                                anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            readonly property string sample: parent.modelData.id === "ai"
                                ? (pane.d && pane.d.ai.percent ? pane.samples.ai : "")
                                : parent.modelData.custom ? (parent.modelData.poll ? "…" : "") : (pane.samples[parent.modelData.id] || "")
                            visible: sample !== ""
                            text: sample
                            color: "white"; font.family: T.font; font.pixelSize: 12; font.weight: Font.Medium
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
                Image { width: 13; height: 13; sourceSize: Qt.size(26, 26); source: T.icon("system-search")
                        anchors.verticalCenter: parent.verticalCenter }
                Text {
                    property var c: pane.d ? pane.d.clock : ({ weekday: true, date: true })
                    text: Qt.formatDateTime(new Date(), [c.weekday ? "ddd" : "", c.date ? "MMM d" : ""].filter(x => x).join(" ")
                          + "  " + (c.h24 ? "HH:mm" : "h:mm") + (c.seconds ? ":ss" : "") + (c.h24 ? "" : " AP")).trim()
                    color: "white"; font.family: T.font; font.pixelSize: 12; font.weight: Font.Medium
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
        Column {
            x: 18
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            spacing: 3
            Text { text: "Menu Bar"; color: "white"; font.family: T.font; font.pixelSize: 20; font.weight: Font.Bold }
            Text { width: pane.width - 36; wrapMode: Text.Wrap
                   text: "Choose what sits next to Spotlight and Control Center. Click any item in the bar for details."
                   color: Qt.rgba(1, 1, 1, 0.7); font.family: T.font; font.pixelSize: 12 }
        }
    }

    // ---- items ---------------------------------------------------------------------------------
    property int dragFrom: -1
    property int dragTo: -1
    readonly property int rowH: 48

    Card {
        header: "Menu Bar Items"
        footer: "Drag ≡ to change the order. Items sit left of Spotlight, first item leftmost."
        Repeater {
            model: pane.items
            Item {
                id: r
                required property var modelData
                required property int index
                property real dy: 0
                readonly property bool dragging: pane.dragFrom === index
                width: parent.width
                height: pane.rowH
                z: dragging ? 10 : 0
                transform: Translate {
                    y: r.dragging ? r.dy
                     : pane.dragFrom < 0 ? 0
                     : (pane.dragFrom < r.index && r.index <= pane.dragTo) ? -pane.rowH
                     : (pane.dragTo <= r.index && r.index < pane.dragFrom) ? pane.rowH : 0
                    Behavior on y { enabled: !r.dragging; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                }

                Rectangle {   // lifted look while dragging
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: 10
                    visible: r.dragging
                    color: Qt.rgba(1, 1, 1, 0.08)
                    border.width: 1
                    border.color: Qt.rgba(pane.accent.r, pane.accent.g, pane.accent.b, 0.6)
                }
                Rectangle {
                    visible: r.index > 0 && !r.dragging
                    x: 76; width: parent.width - x - 14; height: 1
                    color: T.sep
                }

                Column {   // drag handle
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3
                    Repeater { model: 3; Rectangle { width: 12; height: 1.6; radius: 1; color: handle.containsMouse || r.dragging ? T.ink : T.faint } }
                }
                MouseArea {
                    id: handle
                    x: 4; width: 36; height: parent.height
                    hoverEnabled: true
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    property real startY: 0
                    onPressed: m => { startY = mapToItem(pane, 0, m.y).y; pane.dragFrom = r.index; pane.dragTo = r.index }
                    onPositionChanged: m => {
                        if (!pressed) return;
                        r.dy = mapToItem(pane, 0, m.y).y - startY;
                        pane.dragTo = Math.max(0, Math.min(pane.items.length - 1, r.index + Math.round(r.dy / pane.rowH)));
                    }
                    onReleased: {
                        const from = pane.dragFrom, to = pane.dragTo;
                        pane.dragFrom = -1; pane.dragTo = -1; r.dy = 0;
                        if (to !== from && to >= 0) pane.act(["move", r.modelData.id, String(to)]);
                    }
                }

                PaneIcon {
                    x: 44
                    anchors.verticalCenter: parent.verticalCenter
                    size: 24
                    source: pane.iconOf(r.modelData)
                    tint: pane.tintOf(r.modelData)
                }
                Column {
                    x: 78
                    width: parent.width - x - right.width - 24
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Text { width: parent.width; text: r.modelData.name; elide: Text.ElideRight
                           color: r.modelData.shown ? T.ink : T.dim; font.family: T.font; font.pixelSize: 13 }
                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: !r.modelData.custom ? r.modelData.about
                            : [r.modelData.command ? "Click: " + r.modelData.command : "",
                               r.modelData.poll ? "Shows: " + r.modelData.poll + " every " + pane.every(r.modelData.interval) : ""]
                              .filter(x => x).join("   ·   ")
                        color: T.dim; font.family: T.font; font.pixelSize: 11
                    }
                }
                Row {
                    id: right
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12
                    PushButton { visible: r.modelData.custom; label: "Edit"; anchors.verticalCenter: parent.verticalCenter
                                 onClicked: pane.startEdit(r.modelData) }
                    Toggle { checked: r.modelData.shown; accent: pane.accent; anchors.verticalCenter: parent.verticalCenter
                             onToggled: on => pane.act(["show", r.modelData.id, on ? "on" : "off"]) }
                    Rectangle {   // remove
                        width: 20; height: 20; radius: 10
                        anchors.verticalCenter: parent.verticalCenter
                        color: rm.pressed ? Qt.rgba(1, 0.27, 0.23, 0.5) : rm.containsMouse ? Qt.rgba(1, 0.27, 0.23, 0.3) : T.control
                        Rectangle { anchors.centerIn: parent; width: 9; height: 1.6; radius: 1; color: T.ink }
                        MouseArea { id: rm; anchors.fill: parent; hoverEnabled: true; onClicked: pane.act(["remove", r.modelData.id]) }
                    }
                }
            }
        }
        Item {   // empty state
            visible: pane.items.length === 0
            width: parent.width; height: 48
            Text { anchors.centerIn: parent; text: "No items. Add one below."; color: T.dim; font.family: T.font; font.pixelSize: 13 }
        }
    }

    Row {
        width: pane.width
        spacing: 8
        PushButton {
            id: addBtn
            label: "Add Item…"
            primary: true
            accent: pane.accent
            onClicked: {
                const avail = pane.d ? pane.d.available : [];
                const entries = avail.map(a => ({ text: a.name, icon: T.icon(a.icon) }));
                if (entries.length) entries.push({ separator: true });
                entries.push({ text: "Custom Item…", icon: T.icon("system-run") });
                pane.view.openMenu(addBtn, entries, -1, i => {
                    if (i < avail.length) pane.act(["add", avail[i].id]);
                    else pane.startEdit(null);
                });
            }
        }
        PushButton { label: "Restore Defaults"; onClicked: pane.act(["reset"]) }
    }

    // ---- custom item editor --------------------------------------------------------------------
    property bool editing: false
    property string editId: ""
    property string pickedIcon: "utilities-terminal"
    property int pickedEvery: 60
    readonly property var everies: [[5, "5 seconds"], [30, "30 seconds"], [60, "1 minute"], [300, "5 minutes"],
                                    [900, "15 minutes"], [3600, "1 hour"]]
    function every(s) {
        const e = everies.find(x => x[0] === s);
        return e ? e[1] : s + " s";
    }
    function startEdit(it) {
        editId = it ? it.id : "";
        fName.text = it ? it.name : "";
        fCmd.text = it ? it.command : "";
        fPoll.text = it ? it.poll : "";
        pickedIcon = it ? it.icon : "utilities-terminal";
        pickedEvery = it ? it.interval : 60;
        editing = true;
    }
    readonly property bool formOk: fName.text.trim() !== "" && (fCmd.text.trim() !== "" || fPoll.text.trim() !== "")

    component Field: Rectangle {
        property alias text: inp.text
        property string hint
        signal accepted()
        width: 280; height: 26; radius: 7
        color: T.field
        border.width: inp.activeFocus ? 2 : 0
        border.color: Qt.rgba(pane.accent.r, pane.accent.g, pane.accent.b, 0.6)
        TextInput { id: inp; x: 8; width: parent.width - 16; anchors.verticalCenter: parent.verticalCenter; clip: true
                    color: T.ink; font.family: T.font; font.pixelSize: 13; selectionColor: pane.accent
                    onAccepted: parent.accepted()
                    Text { visible: !parent.text; text: parent.parent.hint; color: T.faint; font: parent.font } }
    }

    Card {
        visible: pane.editing
        header: pane.editId ? "Edit Custom Item" : "New Custom Item"
        footer: "Click runs the command. If “Show output of” is set, the bar shows its first line and the menu shows the rest."
        SRow { title: "Name"; Field { id: fName; hint: "Uptime" } }
        SRow { title: "Run on click"; Field { id: fCmd; hint: "ghostty -e btop" } }
        SRow { title: "Show output of"; Field { id: fPoll; hint: "uptime -p   (optional)" } }
        SRow {
            title: "Update every"
            dimmed: fPoll.text.trim() === ""
            PopUp {
                active: fPoll.text.trim() !== ""
                options: pane.everies.map(e => ({ label: e[1], value: e[0] }))
                value: pane.pickedEvery
                onPicked: v => pane.pickedEvery = v
            }
        }
        Item {
            width: parent.width
            height: iconGrid.height + 44
            Text { x: 14; y: 12; text: "Icon"; color: T.ink; font.family: T.font; font.pixelSize: 13 }
            Rectangle { x: 14; width: parent.width - 28; height: 1; color: T.sep }
            Flow {
                id: iconGrid
                x: 14; y: 34
                width: parent.width - 28
                spacing: 6
                Repeater {
                    model: pane.d ? pane.d.icons : []
                    Rectangle {
                        required property string modelData
                        readonly property bool sel: pane.pickedIcon === modelData
                        width: 34; height: 34; radius: 8
                        color: sel ? pane.accent : im.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : T.field
                        Image { anchors.centerIn: parent; width: 18; height: 18; sourceSize: Qt.size(36, 36); source: T.icon(parent.modelData) }
                        MouseArea { id: im; anchors.fill: parent; hoverEnabled: true; onClicked: pane.pickedIcon = parent.modelData }
                    }
                }
            }
        }
        Item {
            width: parent.width; height: 46
            Row {
                anchors.right: parent.right; anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                PushButton { label: "Cancel"; onClicked: pane.editing = false }
                PushButton {
                    label: pane.editId ? "Save" : "Add to Menu Bar"
                    primary: true; accent: pane.accent
                    opacity: pane.formOk ? 1 : 0.4
                    onClicked: {
                        if (!pane.formOk) return;
                        const f = [fName.text.trim(), pane.pickedIcon, fCmd.text.trim(), fPoll.text.trim(), String(pane.pickedEvery)];
                        pane.act(pane.editId ? ["edit-custom", pane.editId].concat(f) : ["add-custom"].concat(f));
                        pane.editing = false;
                    }
                }
            }
        }
    }

    // ---- AI usage ------------------------------------------------------------------------------
    Card {
        visible: pane.hasAi
        header: "AI Usage"
        footer: "The robot's eyes turn yellow at 60% and red at 85% of any limit. Data from lyric-ai-usage, refreshed every minute."
        SRow {
            title: "Show highest usage next to the robot"
            Toggle { checked: !!(pane.d && pane.d.ai.percent); accent: pane.accent
                     onToggled: on => pane.act(["ai-percent", on ? "on" : "off"]) }
        }
        Repeater {
            model: [["claude", "Claude"], ["codex", "Codex"]]
            Item {
                id: prov
                required property var modelData
                readonly property var u: pane.d && pane.d.usage ? pane.d.usage[modelData[0]] : null
                width: parent.width
                height: 64
                Rectangle { x: 14; width: parent.width - 28; height: 1; color: T.sep }
                Text { x: 14; y: 10; text: prov.modelData[1] + (prov.u && prov.u.stale ? "  (last known)" : "")
                       color: T.ink; font.family: T.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                Text { visible: !prov.u; x: 14; y: 32; text: "No data yet"; color: T.dim; font.family: T.font; font.pixelSize: 12 }
                Row {
                    visible: !!prov.u
                    x: 14; y: 32
                    spacing: 18
                    Repeater {
                        model: [["5-hour", "session"], ["Weekly", "week"]]
                        Column {
                            required property var modelData
                            readonly property int p: prov.u ? (prov.u[modelData[1]] || 0) : 0
                            width: (prov.width - 28 - 18) / 2
                            spacing: 5
                            Item {
                                width: parent.width; height: 14
                                Text { text: parent.parent.modelData[0]; color: T.dim; font.family: T.font; font.pixelSize: 11 }
                                Text { anchors.right: parent.right; text: parent.parent.p + "%"; color: T.ink
                                       font.family: T.font; font.pixelSize: 11; font.features: { "tnum": 1 } }
                            }
                            Rectangle {
                                width: parent.width; height: 6; radius: 3; color: Qt.rgba(1, 1, 1, 0.12)
                                Rectangle { visible: parent.parent.p > 0; height: 6; radius: 3
                                            width: Math.max(6, parent.width * Math.min(100, parent.parent.p) / 100)
                                            color: pane.level(parent.parent.p) }
                            }
                        }
                    }
                }
            }
        }
    }

    // ---- weather -------------------------------------------------------------------------------
    Card {
        visible: pane.hasWeather
        header: "Weather"
        footer: "Leave the location empty to let wttr.in guess from your IP. With a VPN on, that is the VPN's country."
        SRow {
            title: "Temperature"
            PopUp {
                options: [{ label: "Celsius (°C)", value: "c" }, { label: "Fahrenheit (°F)", value: "f" }]
                value: pane.d ? pane.d.weather.units : "c"
                onPicked: v => pane.act(["weather-units", v])
            }
        }
        SRow {
            title: "Location"
            Row {
                spacing: 8
                Field { id: fPlace; width: 200; hint: "Automatic"; text: pane.d ? pane.d.weather.place : ""
                        onAccepted: pane.act(["weather-place", fPlace.text.trim()]) }
                PushButton {
                    label: "Set"
                    visible: pane.d && fPlace.text.trim() !== pane.d.weather.place
                    onClicked: pane.act(["weather-place", fPlace.text.trim()])
                }
            }
        }
    }

    // ---- clock ---------------------------------------------------------------------------------
    Card {
        header: "Clock"
        Repeater {
            model: [["weekday", "Show the day of the week"], ["date", "Show date"], ["h24", "Use a 24-hour clock"],
                    ["seconds", "Display the time with seconds"]]
            SRow {
                id: cr
                required property var modelData
                title: modelData[1]
                Toggle { checked: !!(pane.d && pane.d.clock[cr.modelData[0]]); accent: pane.accent
                         onToggled: on => pane.act(["clock", cr.modelData[0], on ? "on" : "off"]) }
            }
        }
    }
}
