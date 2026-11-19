import QtQuick
import "T.js" as T

// System Settings, macOS Tahoe dark appearance, as a pure view: it draws whatever `store` holds and
// asks for changes through act(); shell.qml runs lyric-settings-data and feeds the results back.
// Renders offscreen too (~/claude/archy-cleanup/settings/render).
//
// Tahoe layout: the sidebar is a floating glass panel inset 8 px (18 px corners) holding the traffic
// lights, a capsule search field, the account row and grouped panes with coloured icons; the right
// side has a toolbar (back/forward capsule + pane title) over grouped inset cards.
FocusScope {
    id: view

    property var store: ({})          // { about: {...}, sound: {...}, ... } straight from lyric-settings-data
    property string pane: "general"
    property var backStack: []
    property var forwardStack: []
    property string query: ""
    readonly property color accent: T.accent(store.appearance ? store.appearance.accent : "blue")

    // Appearance > Sidebar icon size
    readonly property var side: ({ small: { row: 24, icon: 16, font: 12 }, medium: { row: 28, icon: 20, font: 13 },
                                   large: { row: 32, icon: 24, font: 14 } })[store.appearance?.sidebar ?? "medium"]
                                ?? { row: 28, icon: 20, font: 13 }
    property alias paneScroll: content.contentY   // the pane's scroll position (render harness)
    signal act(var args)               // ["sound", "volume", "56", "0.5"] -> lyric-settings-data set ...
    signal refresh(string key)         // pane data wanted: lyric-settings-data get KEY
    signal closeRequested()
    signal minimizeRequested()
    signal zoomRequested()
    signal moveRequested()

    implicitWidth: 715
    implicitHeight: 620

    // id, title, icon, tint, data key, parent pane, search words
    readonly property var groups: [
        [pn("wifi", "Wi-Fi", "network-wireless", "#0a84ff", "wifi", "", "wireless network internet"),
         pn("bluetooth", "Bluetooth", "bluetooth", "#0a84ff", "bluetooth", "", "devices headphones"),
         pn("network", "Network", "globe", "#0a84ff", "network", "", "ethernet vpn ip"),
         pn("energy", "Energy", "bolt", "#30b94d", "energy", "", "power mode performance battery")],
        [pn("general", "General", "preferences-system", "#8e8e93", "", "", "about software update storage"),
         pn("appearance", "Appearance", "appearance", "#1c1c1e", "appearance", "", "dark light accent colour color"),
         pn("animations", "Animations", "animations", "#af52de", "animations", "", "motion speed reduce effects windows"),
         pn("dock", "Desktop & Dock", "dock", "#1c1c1e", "dock", "", "dock autohide magnification default apps browser"),
         pn("menubar", "Menu Bar", "menubar", "#0a84ff", "menubar", "", "top bar status items ai usage robot clock cpu weather custom"),
         pn("displays", "Displays", "video-display", "#0a84ff", "displays", "", "monitor resolution scale refresh"),
         pn("wallpaper", "Wallpaper", "preferences-desktop-wallpaper", "#32ade6", "wallpaper", "", "background desktop picture")],
        [pn("notifications", "Notifications", "preferences-system-notifications", "#ff3b30", "notifications", "", "do not disturb focus dnd"),
         pn("sound", "Sound", "audio-volume-high", "#ff2d55", "sound", "", "volume output input microphone speakers")],
        [pn("lockscreen", "Lock Screen", "system-lock-screen", "#1c1c1e", "lockscreen", "", "idle display off screen saver")],
        [pn("keyboard", "Keyboard", "input-keyboard", "#8e8e93", "keyboard", "", "key repeat delay shortcuts"),
         pn("mouse", "Mouse", "input-mouse", "#8e8e93", "mouse", "", "tracking speed scrolling natural pointer")],
        // Toolkit (~/claude/archy-cleanup/toolkit, data from lyric-toolkit through lyric-settings-data)
        [Object.assign(pn("toolkit", "Toolkit", "applications-utilities", "#ff9f0a", "toolkit", "", "tools power user shortcuts menu bar"), { header: "Toolkit" }),
         pn("toggles", "Quick Toggles", "view-app-grid", "#0a84ff", "toggles", "", "dark mode light trash eject hidden files mute microphone mic"),
         pn("colorpicker", "Color Picker", "color-select", "#ff2d55", "colorpicker", "", "colour eyedropper hex rgb pick"),
         pn("ocr", "Copy Text from Screen", "format-text-rich", "#30b94d", "ocr", "", "ocr text recognition tesseract copy"),
         pn("screenshot", "Screenshot", "accessories-screenshot", "#636366", "screenshot", "", "capture screen grab annotate arrow blur editor"),
         pn("scratchpad", "Scratchpad", "accessories-text-editor", "#e0a800", "scratchpad", "", "notes sticky floating text"),
         pn("cleanurl", "Clean Links", "insert-link", "#0a84ff", "cleanurl", "", "url tracking utm clipboard strip"),
         pn("mixer", "Volume Mixer", "audio-volume-medium", "#ff2d55", "mixer", "", "per app volume sound apps"),
         pn("awake", "Keep Awake", "display-brightness", "#ff9f0a", "awake", "", "caffeine amphetamine stay awake lid jiggle sleep"),
         pn("stats", "System Stats", "utilities-system-monitor", "#30b94d", "stats", "", "temperature cpu gpu battery health sensors"),
         pn("cleaner", "Cleaner", "edit-clear-all", "#32ade6", "cleaner", "", "cache logs junk free space purge"),
         pn("packages", "Packages", "package-x-generic", "#af52de", "packages", "", "pacman aur yay install remove update homebrew"),
         pn("uninstaller", "Uninstaller", "user-trash", "#ff3b30", "uninstaller", "", "remove app leftovers config"),
         pn("shelf", "Drop Shelf", "folder-download", "#5e5ce6", "shelf", "", "drag drop files collect yoink"),
         pn("dockpreview", "Dock Previews", "dock", "#1c1c1e", "dockpreview", "", "window peek hover thumbnails"),
         pn("switcher", "Window Switcher", "window-new", "#5e5ce6", "switcher", "", "alt tab windows thumbnails"),
         pn("camera", "Camera Preview", "camera-web", "#30b94d", "camera", "", "webcam mirror video call"),
         pn("cleaning", "Cleaning Mode", "preferences-desktop-accessibility", "#32ade6", "cleaning", "", "lock keyboard mouse wipe"),
         pn("input", "Input Tweaks", "input-mouse", "#8e8e93", "input", "", "middle click reverse scroll quit last window green button maximize right alt hjkl vim arrows karabiner"),
         pn("clipboard", "Clipboard History", "edit-copy", "#0a84ff", "clipboard", "", "maccy paste pin history copy"),
         pn("focus", "Focus", "alarm", "#ff9f0a", "focus", "", "timer pomodoro selfcontrol block sites distraction"),
         pn("radial", "Radial Snap", "view-app-grid", "#bf5af2", "radial", "", "loop rectangle window snap halves quarters"),
         pn("spotlight", "Spotlight Extras", "system-search", "#8e8e93", "spotlight", "", "raycast alfred quicklinks snippets perplexity"),
         pn("bogapps", "Bog's Apps", "package-x-generic", "#ff375f", "bogapps", "", "bog setup apps install mac obsidian obs")]
    ]
    readonly property var subpanes: [
        pn("about", "About", "computer", "#8e8e93", "about", "general", "mac model chip memory"),
        pn("update", "Software Update", "system-software-update", "#8e8e93", "update", "general", "packages upgrade pacman"),
        pn("storage", "Storage", "drive-harddisk", "#8e8e93", "storage", "general", "disk space"),
        pn("shortcuts", "Keyboard Shortcuts", "input-keyboard", "#8e8e93", "shortcuts", "keyboard", "keybinds hotkeys bindings rebind")
    ]
    function pn(id, title, icon, tint, key, parentId, words) {
        return { id, title, icon: id === "appearance" ? "appearance" : T.icon(icon), tint, key, parentId, words };
    }
    readonly property var all: groups.reduce((a, g) => a.concat(Array.from(g)), []).concat(Array.from(subpanes))
    function info(id) { return all.find(p => p.id === id) || all[0] }
    readonly property var current: info(pane)
    readonly property var matches: query.trim() === "" ? [] : all.filter(p =>
        (p.title + " " + p.words).toLowerCase().includes(query.trim().toLowerCase()))

    function go(id) {
        if (id === pane) return;
        backStack = backStack.concat([pane]);
        forwardStack = [];
        pane = id;
    }
    function back() {
        if (!backStack.length) return;
        forwardStack = forwardStack.concat([pane]);
        pane = backStack[backStack.length - 1];
        backStack = backStack.slice(0, -1);
    }
    function forward() {
        if (!forwardStack.length) return;
        backStack = backStack.concat([pane]);
        pane = forwardStack[forwardStack.length - 1];
        forwardStack = forwardStack.slice(0, -1);
    }
    onPaneChanged: if (current && current.key) refresh(current.key)
    Component.onCompleted: if (current && current.key) refresh(current.key)

    // ---- pop-up menus (PopUp.qml finds this through its parents) -------------------------------
    property var menuPick: null
    function openMenu(anchor, entries, current, pick) {
        const p = anchor.mapToItem(view, 0, 0);
        menu.entries = entries;
        menu.current = current;
        menuPick = pick;
        overlay.visible = true;
        Qt.callLater(() => {
            menu.x = Math.max(8, Math.min(view.width - menu.width - 8, p.x - 18));
            menu.y = Math.max(8, Math.min(view.height - menu.height - 8, p.y + anchor.height / 2 - menu.rowY(current) - 12 - 5));
            menu.forceActiveFocus();
        });
    }
    function closeMenu() { overlay.visible = false; menuPick = null; view.forceActiveFocus() }

    Keys.onPressed: e => {
        if ((e.modifiers & Qt.ControlModifier) && e.key === Qt.Key_W) { closeRequested(); e.accepted = true }
        else if ((e.modifiers & Qt.ControlModifier) && e.key === Qt.Key_F) { search.forceActiveFocus(); e.accepted = true }
        else if ((e.modifiers & Qt.AltModifier) && e.key === Qt.Key_Left) { back(); e.accepted = true }
        else if ((e.modifiers & Qt.AltModifier) && e.key === Qt.Key_Right) { forward(); e.accepted = true }
    }

    // ---- window -------------------------------------------------------------------------------
    Rectangle {
        anchors.fill: parent
        radius: 20          // Tahoe uses 26; matches the Hyprland rounding cap (apps/settings.lua)
        color: T.bg
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.1)
    }

    // ---- sidebar ------------------------------------------------------------------------------
    Rectangle {
        id: side
        x: 8
        y: 8
        width: 215
        height: parent.height - 16
        radius: 18
        color: T.sidebar
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.07)

        MouseArea { width: parent.width; height: 44; onPressed: view.moveRequested() }

        Row {   // traffic lights
            x: 12
            y: 12
            spacing: 8
            Repeater {
                model: [["#ff5f57", "×", () => view.closeRequested()], ["#febc2e", "−", () => view.minimizeRequested()],
                        ["#28c840", "+", () => view.zoomRequested()]]
                Rectangle {
                    required property var modelData
                    width: 12
                    height: 12
                    radius: 6
                    color: modelData[0]
                    border.width: 0.5
                    border.color: Qt.rgba(0, 0, 0, 0.2)
                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -0.5
                        visible: lights.hovered
                        text: modelData[1]
                        color: Qt.rgba(0, 0, 0, 0.55)
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                    MouseArea { anchors.fill: parent; onClicked: parent.modelData[2]() }
                }
            }
            HoverHandler { id: lights }
        }

        Rectangle {   // search
            id: searchBox
            x: 10
            y: 40
            width: parent.width - 20
            height: 28
            radius: 14
            color: T.field
            border.width: search.activeFocus ? 2 : 0
            border.color: Qt.alpha(view.accent, 0.6)
            Image { x: 9; anchors.verticalCenter: parent.verticalCenter; width: 13; height: 13; opacity: 0.5
                    source: T.icon("system-search"); sourceSize: Qt.size(26, 26) }
            TextInput {
                id: search
                x: 28
                width: parent.width - 36
                anchors.verticalCenter: parent.verticalCenter
                color: T.ink
                font.family: T.font
                font.pixelSize: 13
                clip: true
                selectionColor: view.accent
                text: view.query
                onTextEdited: view.query = text
                Keys.onReturnPressed: if (view.matches.length) { view.go(view.matches[0].id); view.query = "" }
                Keys.onEscapePressed: { view.query = ""; view.forceActiveFocus() }
                Text { visible: !parent.text; text: "Search"; color: T.faint; font: parent.font }
            }
        }

        Flickable {
            id: sideList
            x: 0
            y: 76
            width: parent.width
            height: parent.height - y - 6
            contentHeight: sideCol.implicitHeight + 8
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: sideCol
                x: 10
                width: parent.width - 20
                spacing: 12

                Item {   // account row
                    visible: view.query === ""
                    width: parent.width
                    height: 46
                    Rectangle {
                        x: 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34
                        height: 34
                        radius: 17
                        gradient: Gradient {
                            GradientStop { position: 0; color: "#a2a2a7" }
                            GradientStop { position: 1; color: "#6e6e73" }
                        }
                        Text { anchors.centerIn: parent; text: (view.store.about?.user || "L").slice(0, 1)
                               color: "white"; font.family: T.font; font.pixelSize: 15; font.weight: Font.DemiBold }
                    }
                    Column {
                        x: 44
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1
                        Text { text: view.store.about?.user || "Lyric"; color: T.ink; font.family: T.font
                               font.pixelSize: 13; font.weight: Font.DemiBold }
                        Text { text: "Local Account"; color: T.dim; font.family: T.font; font.pixelSize: 11 }
                    }
                    MouseArea { anchors.fill: parent; onClicked: view.go("about") }
                }

                Repeater {
                    model: view.query === "" ? view.groups : [view.matches]
                    Column {
                        required property var modelData
                        width: sideCol.width
                        Text {   // group caption (Toolkit)
                            visible: !!(parent.modelData.length && parent.modelData[0].header) && view.query === ""
                            height: visible ? 22 : 0
                            x: 8
                            text: visible ? parent.modelData[0].header : ""
                            color: T.dim; font.family: T.font; font.pixelSize: 11; font.weight: Font.DemiBold
                        }
                        Repeater {
                            model: parent.modelData
                            Rectangle {
                                required property var modelData
                                readonly property bool sel: view.pane === modelData.id || view.current?.parentId === modelData.id
                                width: sideCol.width
                                height: view.side.row
                                radius: 8
                                color: sel ? view.accent : "transparent"
                                PaneIcon { x: 6; anchors.verticalCenter: parent.verticalCenter; size: view.side.icon
                                           source: parent.modelData.icon; tint: parent.modelData.tint }
                                Text {
                                    x: view.side.icon + 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 40
                                    elide: Text.ElideRight
                                    text: parent.modelData.title
                                    color: parent.sel ? "white" : T.ink
                                    font.family: T.font
                                    font.pixelSize: view.side.font
                                }
                                MouseArea { anchors.fill: parent; onClicked: { view.go(parent.modelData.id); view.query = "" } }
                            }
                        }
                    }
                }
                Text {
                    visible: view.query !== "" && view.matches.length === 0
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: "No Results"
                    color: T.dim
                    font.family: T.font
                    font.pixelSize: 13
                }
            }
        }
    }

    // ---- toolbar ------------------------------------------------------------------------------
    Item {
        id: toolbar
        x: side.x + side.width + 8
        y: 0
        width: parent.width - x
        height: 52
        MouseArea { anchors.fill: parent; onPressed: view.moveRequested(); onDoubleClicked: view.zoomRequested() }
        Rectangle {
            id: nav
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 62
            height: 30
            radius: 15
            color: Qt.rgba(1, 1, 1, 0.07)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.08)
            Row {
                anchors.centerIn: parent
                Repeater {
                    model: [["go-previous", view.backStack.length > 0, () => view.back()],
                            ["go-next", view.forwardStack.length > 0, () => view.forward()]]
                    Item {
                        required property var modelData
                        width: 30
                        height: 30
                        Image { anchors.centerIn: parent; width: 14; height: 14; sourceSize: Qt.size(28, 28)
                                source: T.icon(parent.modelData[0]); opacity: parent.modelData[1] ? 0.85 : 0.25 }
                        MouseArea { anchors.fill: parent; enabled: parent.modelData[1]; onClicked: parent.modelData[2]() }
                    }
                }
            }
        }
        Text {
            x: nav.x + nav.width + 12
            anchors.verticalCenter: parent.verticalCenter
            text: view.current?.title ?? ""
            color: T.ink
            font.family: T.font
            font.pixelSize: 15
            font.weight: Font.Bold
        }
    }

    // ---- pane ---------------------------------------------------------------------------------
    Flickable {
        id: content
        x: toolbar.x
        y: toolbar.height
        width: toolbar.width
        height: parent.height - y - 8
        contentHeight: loader.height + 28
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Loader {
            id: loader
            x: 20
            y: 4
            width: content.width - 40
            source: "Pane" + view.pane.charAt(0).toUpperCase() + view.pane.slice(1) + ".qml"
            onLoaded: { item.view = view; item.width = Qt.binding(() => loader.width) }
        }
    }
    Rectangle {   // scroll indicator
        visible: content.contentHeight > content.height
        x: content.x + content.width - 7
        y: content.y + content.visibleArea.yPosition * content.height
        width: 4
        height: content.visibleArea.heightRatio * content.height
        radius: 2
        color: Qt.rgba(1, 1, 1, content.moving ? 0.35 : 0.0)
        Behavior on color { ColorAnimation { duration: 300 } }
    }

    // ---- menu overlay -------------------------------------------------------------------------
    Item {
        id: overlay
        anchors.fill: parent
        visible: false
        z: 100
        MouseArea { anchors.fill: parent; onPressed: view.closeMenu() }
        MacMenuView {
            id: menu
            width: implicitWidth
            height: implicitHeight
            onActivated: i => { const f = view.menuPick; view.closeMenu(); if (f) f(i) }
            onDismiss: view.closeMenu()
        }
    }
}
