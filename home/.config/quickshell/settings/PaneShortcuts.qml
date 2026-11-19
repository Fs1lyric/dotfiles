import QtQuick
import "T.js" as T

// Keyboard Shortcuts (Keyboard > Keyboard Shortcuts): every Hyprland bind from hypr/lyric/bindings/*.lua and
// hypr/bindings.lua, filterable by category and searchable. Click a shortcut's keys and press the new combination
// to rebind it (Esc cancels, Backspace turns it off); the checkbox turns a shortcut off; Add Shortcut runs any
// command. lyric-settings-data writes the changes as a guarded block in hypr/bindings.lua and reloads Hyprland.
Column {
    id: pane
    property Item view
    readonly property var d: view ? view.store.shortcuts || null : null
    readonly property color accent: view ? view.accent : "#0a84ff"
    property string cat: "All"
    property string search: ""
    property string recording: ""        // default keys of the row being recorded, "__new" for the add form
    property bool adding: false
    property string newKeys: ""
    spacing: 14

    // ---- keys <-> text ------------------------------------------------------------------------
    readonly property var mods: ["SUPER", "CTRL", "ALT", "SHIFT"]
    readonly property var symbols: ({ SUPER: "⌘", CTRL: "⌃", ALT: "⌥", SHIFT: "⇧", RETURN: "↩", TAB: "⇥",
        BACKSPACE: "⌫", DELETE: "⌦", ESCAPE: "⎋", LEFT: "←", RIGHT: "→", UP: "↑", DOWN: "↓", SPACE: "Space",
        COMMA: ",", PERIOD: ".", SLASH: "/", MINUS: "-", EQUAL: "=", GRAVE: "`", SEMICOLON: ";", APOSTROPHE: "'",
        BACKSLASH: "\\", BRACKETLEFT: "[", BRACKETRIGHT: "]", PRINT: "Print", PRIOR: "Page Up", NEXT: "Page Down" })
    function caps(keys) {
        return keys.split("+").map(t => t.trim()).filter(t => t).map(t => {
            const u = t.toUpperCase();
            if (symbols[u]) return symbols[u];
            if (u.startsWith("XF86")) return t.slice(4).replace(/^Audio|^Mon/, "").replace(/([a-z])([A-Z])/g, "$1 $2");
            return t.length === 1 ? u : t.charAt(0).toUpperCase() + t.slice(1).toLowerCase();
        });
    }
    function norm(keys) {
        const t = keys.split("+").map(x => x.trim().toUpperCase()).filter(x => x);
        return t.filter(x => mods.indexOf(x) >= 0).sort().concat(t.filter(x => mods.indexOf(x) < 0)).join("+");
    }
    readonly property var named: ({ [Qt.Key_Return]: "RETURN", [Qt.Key_Enter]: "RETURN", [Qt.Key_Space]: "SPACE",
        [Qt.Key_Tab]: "TAB", [Qt.Key_Backtab]: "TAB", [Qt.Key_Delete]: "DELETE", [Qt.Key_Left]: "LEFT",
        [Qt.Key_Right]: "RIGHT", [Qt.Key_Up]: "UP", [Qt.Key_Down]: "DOWN", [Qt.Key_Home]: "HOME", [Qt.Key_End]: "END",
        [Qt.Key_PageUp]: "PRIOR", [Qt.Key_PageDown]: "NEXT", [Qt.Key_Insert]: "INSERT", [Qt.Key_Print]: "PRINT",
        [Qt.Key_Comma]: "COMMA", [Qt.Key_Period]: "PERIOD", [Qt.Key_Slash]: "SLASH", [Qt.Key_Minus]: "MINUS",
        [Qt.Key_Equal]: "EQUAL", [Qt.Key_QuoteLeft]: "GRAVE", [Qt.Key_Semicolon]: "SEMICOLON",
        [Qt.Key_Apostrophe]: "APOSTROPHE", [Qt.Key_Backslash]: "BACKSLASH", [Qt.Key_BracketLeft]: "BRACKETLEFT",
        [Qt.Key_BracketRight]: "BRACKETRIGHT" })
    function keyName(e) {
        const k = e.key;
        if (k >= Qt.Key_A && k <= Qt.Key_Z) return String.fromCharCode(k);
        if (k >= Qt.Key_0 && k <= Qt.Key_9) return String.fromCharCode(k);
        if (k >= Qt.Key_F1 && k <= Qt.Key_F24) return "F" + (k - Qt.Key_F1 + 1);
        return named[k] || "";
    }
    function combo(e) {
        const m = [];
        if (e.modifiers & Qt.MetaModifier) m.push("SUPER");
        if (e.modifiers & Qt.ControlModifier) m.push("CTRL");
        if (e.modifiers & Qt.AltModifier) m.push("ALT");
        if (e.modifiers & Qt.ShiftModifier) m.push("SHIFT");
        const k = keyName(e);
        return k ? m.concat([k]).join(" + ") : "";
    }

    // ---- data ---------------------------------------------------------------------------------
    readonly property var binds: d ? d.binds : []
    readonly property var used: {   // normalised keys -> descriptions, enabled shortcuts only
        const o = {};
        binds.forEach(b => { if (b.enabled) { const n = norm(b.keys); (o[n] = o[n] || []).push(b.desc) } });
        return o;
    }
    readonly property var shown: binds.filter(b =>
        (cat === "All" || b.category === cat) &&
        (!search || (b.desc + " " + caps(b.keys).join(" ") + " " + b.keys).toLowerCase().indexOf(search.toLowerCase()) >= 0))
    readonly property int changedCount: binds.filter(b => b.custom || !b.enabled || b.keys !== b.default).length

    function act(args) { view.act(["shortcuts"].concat(args)) }

    Item {   // catches the combination while recording
        id: catcher
        width: 0; height: 0
        focus: pane.recording !== ""
        Keys.onPressed: e => {
            e.accepted = true;
            if (e.key === Qt.Key_Escape) { pane.recording = ""; return }
            if (e.key === Qt.Key_Backspace && !e.modifiers && pane.recording !== "__new") {
                pane.act(["disable", pane.recording]); pane.recording = ""; return
            }
            const c = pane.combo(e);
            if (!c) return;   // a modifier on its own: keep waiting
            if (pane.recording === "__new") pane.newKeys = c;
            else pane.act(["rebind", pane.recording, c]);
            pane.recording = "";
        }
    }

    // ---- search + categories ------------------------------------------------------------------
    Rectangle {
        width: pane.width
        height: 30
        radius: 9
        color: T.field
        border.width: searchIn.activeFocus ? 2 : 0
        border.color: Qt.rgba(pane.accent.r, pane.accent.g, pane.accent.b, 0.6)
        Image { x: 10; anchors.verticalCenter: parent.verticalCenter; width: 13; height: 13
                sourceSize: Qt.size(26, 26); source: T.icon("system-search"); opacity: 0.6 }
        TextInput {
            id: searchIn
            x: 30; width: parent.width - 40
            anchors.verticalCenter: parent.verticalCenter
            color: T.ink; font.family: T.font; font.pixelSize: 13
            selectionColor: pane.accent
            clip: true
            onTextChanged: pane.search = text
            Text { visible: !parent.text; text: "Search shortcuts"; color: T.faint; font: parent.font }
        }
    }
    Flow {
        width: pane.width
        spacing: 6
        Repeater {
            model: ["All"].concat(pane.d ? pane.d.categories : [])
            Rectangle {
                required property var modelData
                readonly property bool sel: pane.cat === modelData
                height: 24; radius: 12
                width: lbl.implicitWidth + 22
                color: sel ? pane.accent : cm.pressed ? Qt.rgba(1, 1, 1, 0.2) : T.control
                Text { id: lbl; anchors.centerIn: parent; text: parent.modelData
                       color: parent.sel ? "white" : T.ink; font.family: T.font; font.pixelSize: 12
                       font.weight: parent.sel ? Font.DemiBold : Font.Normal }
                MouseArea { id: cm; anchors.fill: parent; onClicked: pane.cat = parent.modelData }
            }
        }
    }

    // ---- add form -----------------------------------------------------------------------------
    component Field: Rectangle {
        property alias text: inp.text
        property string hint
        width: 230; height: 26; radius: 7
        color: T.field
        border.width: inp.activeFocus ? 2 : 0
        border.color: Qt.rgba(pane.accent.r, pane.accent.g, pane.accent.b, 0.6)
        TextInput { id: inp; x: 8; width: parent.width - 16; anchors.verticalCenter: parent.verticalCenter; clip: true
                    color: T.ink; font.family: T.font; font.pixelSize: 13; selectionColor: pane.accent
                    Text { visible: !parent.text; text: parent.parent.hint; color: T.faint; font: parent.font } }
    }
    component Caps: Rectangle {   // the clickable keycap group of one shortcut
        id: kc
        property string keys
        property bool live: false
        property bool off: false
        signal clicked()
        height: 24; radius: 7
        width: live ? recTxt.implicitWidth + 20 : row.implicitWidth + 10
        color: live ? Qt.rgba(pane.accent.r, pane.accent.g, pane.accent.b, 0.22) : kcm.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
        border.width: live ? 1.5 : 0
        border.color: pane.accent
        Text { id: recTxt; visible: kc.live; anchors.centerIn: parent; text: "Type shortcut…"
               color: T.ink; font.family: T.font; font.pixelSize: 12 }
        Row {
            id: row
            visible: !kc.live
            anchors.centerIn: parent
            spacing: 3
            opacity: kc.off ? 0.35 : 1
            Repeater {
                model: kc.keys ? pane.caps(kc.keys) : ["Add keys"]
                Rectangle {
                    required property var modelData
                    height: 20; radius: 5
                    width: Math.max(20, cap.implicitWidth + 10)
                    color: kc.keys ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
                    border.width: 1; border.color: Qt.rgba(1, 1, 1, kc.keys ? 0.08 : 0.2)
                    Rectangle { visible: !!kc.keys; anchors.bottom: parent.bottom; width: parent.width; height: 2
                                radius: 5; color: Qt.rgba(0, 0, 0, 0.25) }
                    Text { id: cap; anchors.centerIn: parent; text: parent.modelData
                           color: kc.keys ? T.ink : T.dim; font.family: T.font; font.pixelSize: 12; font.weight: Font.Medium }
                }
            }
        }
        MouseArea { id: kcm; anchors.fill: parent; hoverEnabled: true; onClicked: kc.clicked() }
    }

    Card {
        visible: pane.adding
        header: "New Shortcut"
        SRow { title: "Name"; Field { id: fName; hint: "Open Spotify" } }
        SRow { title: "Command"; Field { id: fCmd; hint: "spotify" } }
        SRow {
            title: "Keys"
            subtitle: pane.newKeys && pane.used[pane.norm(pane.newKeys)] ? "Already used by " + pane.used[pane.norm(pane.newKeys)].join(", ") : ""
            Caps { keys: pane.newKeys; live: pane.recording === "__new"; onClicked: pane.recording = "__new" }
        }
        SRow {
            title: ""
            PushButton { label: "Cancel"; onClicked: { pane.adding = false; pane.newKeys = ""; fName.text = ""; fCmd.text = "" } }
            PushButton {
                label: "Add"; primary: true; accent: pane.accent
                opacity: fName.text.trim() && fCmd.text.trim() && pane.newKeys ? 1 : 0.4
                onClicked: {
                    if (!(fName.text.trim() && fCmd.text.trim() && pane.newKeys)) return;
                    pane.act(["add", pane.newKeys, fName.text.trim(), fCmd.text.trim()]);
                    pane.adding = false; pane.newKeys = ""; fName.text = ""; fCmd.text = ""; pane.cat = "All";
                }
            }
        }
    }

    // ---- the list -----------------------------------------------------------------------------
    Card {
        footer: pane.binds.length ? "Click a shortcut to record a new one. Esc cancels, ⌫ turns it off. "
                                   + "Shortcuts made in loops (workspaces 1–10) are not listed." : ""
        Repeater {
            model: pane.shown
            SRow {
                id: r
                required property var modelData
                readonly property var others: (pane.used[pane.norm(modelData.keys)] || []).filter(x => x !== modelData.desc)
                readonly property bool changed: modelData.keys !== modelData.default
                title: modelData.desc
                subtitle: (pane.cat === "All" ? modelData.category : "")
                    + (others.length && modelData.enabled ? (pane.cat === "All" ? " · " : "") + "⚠ Also " + others.join(", ") : "")
                    + (!modelData.editable ? (pane.cat === "All" || others.length ? " · " : "") + "Can only be turned off" : "")
                dimmed: !modelData.enabled
                minHeight: 38
                Rectangle {   // checkbox
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16; height: 16; radius: 4
                    color: r.modelData.enabled ? pane.accent : T.control
                    border.width: r.modelData.enabled ? 0 : 1; border.color: Qt.rgba(1, 1, 1, 0.15)
                    Text { visible: r.modelData.enabled; anchors.centerIn: parent; text: "✓"; color: "white"
                           font.pixelSize: 11; font.weight: Font.Bold }
                    MouseArea { anchors.fill: parent; anchors.margins: -4; enabled: !r.modelData.custom
                                onClicked: pane.act([r.modelData.enabled ? "disable" : "enable", r.modelData.default]) }
                }
                Item {   // fixed-width keycap column so the checkboxes line up
                    width: 150; height: 24
                    anchors.verticalCenter: parent.verticalCenter
                    Caps {
                        anchors.right: parent.right
                        keys: r.modelData.keys
                        off: !r.modelData.enabled
                        live: pane.recording === r.modelData.default
                        onClicked: if (r.modelData.editable && !r.modelData.custom) pane.recording = r.modelData.default
                    }
                }
                Text {   // restore this one / delete a custom one (keeps its slot so columns stay put)
                    opacity: r.changed || r.modelData.custom || !r.modelData.enabled ? 1 : 0
                    width: 12
                    horizontalAlignment: Text.AlignHCenter
                    anchors.verticalCenter: parent.verticalCenter
                    text: r.modelData.custom ? "×" : "↺"
                    color: T.dim; font.family: T.font; font.pixelSize: r.modelData.custom ? 17 : 14
                    MouseArea { anchors.fill: parent; anchors.margins: -5; enabled: parent.opacity > 0
                                onClicked: pane.act(r.modelData.custom ? ["remove", r.modelData.keys] : ["reset", r.modelData.default]) }
                }
            }
        }
        SRow {
            visible: pane.d && !pane.shown.length
            title: pane.d ? "No shortcuts match “" + pane.search + "”" : "Loading shortcuts…"
            dimmed: true
        }
    }

    Item {
        width: pane.width
        height: 24
        PushButton { visible: pane.changedCount > 0; label: "Restore Defaults"; onClicked: pane.act(["reset", "all"]) }
        PushButton { anchors.right: parent.right; label: "Add Shortcut…"; primary: true; accent: pane.accent
                     onClicked: { pane.adding = true; pane.cat = "All" } }
    }
}
