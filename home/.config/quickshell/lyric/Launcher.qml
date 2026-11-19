import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

// Launcher + menu, centred a third of the way down so it stays put while results change.
//   `qs -c lyric ipc call launcher toggle menu`   opens Omarchy omenu with Apple styling
//   `qs -c lyric ipc call launcher toggle apps`   opens Spotlight (Spotlight.qml)
//   `qs -c lyric ipc call launcher toggle wallpapers`   straight to the wallpaper grid
// Type to filter (at the menu's top level it searches every section and every app).
// Up/Down or Ctrl+J/K move, Enter opens, Backspace on an empty search goes back, Escape closes.
// Lists like wallpapers and default apps come from ~/.local/bin/lyric-menu-list.
// Wallpapers show as a thumbnail grid: arrows move in both directions.
PanelWindow {
    id: launcher

    readonly property bool shown: Panels.open === "launcher"
    readonly property int maxRows: 9   // visible at once; the list scrolls
    property var path: []          // [] = menu top level; ["settings"]; ["defaults", <item>]; ["apps"]
    property bool cameFromMenu: false
    property int selected: 0
    property var counts: ({})      // desktop id -> launches, saved in ~/.local/state/lyric/launcher.json
    property var listItems: []     // rows produced by lyric-menu-list for the open list
    property bool listLoading: false
    readonly property bool grid: top !== null && typeof top === "object" && top.list[0] === "wallpapers"
    readonly property int gridColumns: 4

    screen: Panels.screen ?? Quickshell.screens[0]
    visible: shown || card.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusiveZone: -1
    WlrLayershell.namespace: "qs-lyric-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function toggle(mode) {
        // Super+Alt+Space and the Copilot key ask for "apps": that is Spotlight.qml now.
        if (mode === "apps") { Panels.toggle("spotlight"); return; }
        // Super+Space uses the restored Omarchy menu.
        if (mode === "menu" || mode === "") {
            Panels.close();
            Quickshell.execDetached(["omenu", "toggle"]);
            return;
        }
        const target = mode === "apps" ? ["apps"] : mode === "wallpapers" ? ["style", menu.style[0]] : [];
        if (shown && JSON.stringify(path) === JSON.stringify(target)) { Panels.close(); return; }
        cameFromMenu = false;
        go(target);
        if (!shown) Panels.toggle("launcher");
    }
    function go(p) {
        path = p;
        search.text = "";
        selected = 0;
        const t = p[p.length - 1];
        if (t && t.list) loadList(t.list);
        Qt.callLater(() => search.forceActiveFocus());
    }
    function back() {
        if (path.length === 0 || (path.length === 1 && path[0] === "apps" && !cameFromMenu)) Panels.close();
        else go(path.slice(0, -1));
    }

    IpcHandler {
        target: "launcher"
        function toggle(mode: string): void { launcher.toggle(mode) }
    }

    // ---- menu ------------------------------------------------------------------------

    readonly property var sections: [
        { key: "apps", icon: "󰀻", label: "Apps", hint: "everything installed" },
        { key: "trigger", icon: "󰔡", label: "Trigger", hint: "capture, record, toggles" },
        { key: "style", icon: "󰏘", label: "Style", hint: "wallpaper" },
        { key: "settings", icon: "󰒓", label: "Settings", hint: "network, power, configs" },
        { key: "defaults", icon: "󰁕", label: "Defaults", hint: "which app opens what" },
        { key: "install", icon: "󰏔", label: "Install", hint: "packages, updates" },
        { key: "remove", icon: "󰆴", label: "Remove", hint: "packages" },
        { key: "system", icon: "󰐥", label: "System", hint: "lock, suspend, reboot" }
    ]

    readonly property var menu: ({
        // The short sleep lets the menu fade out before anything captures the screen.
        trigger: [
            { icon: "󰩭", label: "Screenshot region", cmd: "sleep 0.25; lyric-shell screenshot region" },
            { icon: "󰍹", label: "Screenshot screen", cmd: "sleep 0.25; lyric-shell screenshot full" },
            { icon: "󰑊", label: "Record region", cmd: "sleep 0.25; lyric-record region" },
            { icon: "󰍬", label: "Record region with sound", cmd: "sleep 0.25; lyric-record region --sound" },
            { icon: "󰹑", label: "Record screen", cmd: "sleep 0.25; lyric-record screen" },
            { icon: "󰓛", label: "Stop recording", cmd: "lyric-record stop" },
            { icon: "󰊄", label: "Copy text from screen", hint: "ocr", cmd: "sleep 0.25; lyric-util ocr" },
            { icon: "󰈊", label: "Colour picker", cmd: "sleep 0.25; hyprpicker -a" },
            { icon: "󰖔", label: "Night light", hint: "toggle", cmd: "lyric-util nightlight" },
            { icon: "󰂛", label: "Do not disturb", hint: "toggle", cmd: "qs -c lyric ipc call notifications toggleDnd" },
            { icon: "󰒲", label: "Stay awake", hint: "toggle", cmd: "lyric-shell caffeine toggle" },
            { icon: "󱂬", label: "Window gaps", hint: "toggle", cmd: "lyric-window toggle window-no-gaps" }
        ],
        install: [
            { icon: "󰣇", label: "Package", hint: "pacman", cmd: "lyric-launch tui --app-id=lyric.terminal lyric-pkg install" },
            { icon: "󰣇", label: "AUR package", hint: "aur", cmd: "lyric-launch tui --app-id=lyric.terminal lyric-pkg aur" },
            { icon: "󰚰", label: "Update system", cmd: "lyric-launch tui --app-id=lyric.terminal lyric-pkg update" }
        ],
        remove: [
            { icon: "󰆴", label: "Package", hint: "pacman", cmd: "lyric-launch tui --app-id=lyric.terminal lyric-pkg remove" }
        ],
        settings: [
            { icon: "󰖩", label: "Wi-Fi, Bluetooth, audio", cmd: "qs -c lyric ipc call panel toggle control" },
            { icon: "󰛳", label: "Network", hint: "nmtui", cmd: "lyric-launch tui --app-id=lyric.terminal nmtui" },
            { icon: "󰌪", label: "Power profile", list: ["power"] },
            { icon: "󰧹", label: "Keybindings", cmd: "lyric-util keys" },
            { icon: "󰍹", label: "Monitors", hint: "monitors.lua", cmd: "lyric-launch editor ~/.config/hypr/monitors.lua" },
            { icon: "󰌌", label: "Input", hint: "input.lua", cmd: "lyric-launch editor ~/.config/hypr/input.lua" },
            { icon: "󱁻", label: "Hyprland config", hint: "hyprland.lua", cmd: "lyric-launch editor ~/.config/hypr/hyprland.lua" }
        ],
        style: [
            { icon: "󰋩", label: "Wallpaper", list: ["wallpapers"] },
            { icon: "󰒝", label: "Random wallpaper", cmd: "lyric-shell wallpaper random" },
            { icon: "󰏘", label: "Colours", hint: "colors.toml", cmd: "lyric-launch editor ~/.config/lyric-theme/colors.toml" }
        ],
        defaults: [
            { icon: "󰖟", label: "Web browser", list: ["defaults", "browser"] },
            { icon: "󰆍", label: "Terminal", list: ["defaults", "terminal"] },
            { icon: "󰉋", label: "File manager", list: ["defaults", "files"] },
            { icon: "󰷈", label: "Text editor", list: ["defaults", "editor"] },
            { icon: "󰋩", label: "Image viewer", list: ["defaults", "images"] },
            { icon: "󰈦", label: "PDF viewer", list: ["defaults", "pdf"] },
            { icon: "󰕧", label: "Video player", list: ["defaults", "video"] },
            { icon: "󰝚", label: "Music player", list: ["defaults", "music"] },
            { icon: "󰇮", label: "Email", list: ["defaults", "email"] }
        ],
        system: [
            { icon: "󰌾", label: "Lock", cmd: "loginctl lock-session" },
            { icon: "󰒲", label: "Suspend", cmd: "systemctl suspend" },
            { icon: "󰍃", label: "Log out", cmd: "uwsm stop" },
            { icon: "󰜉", label: "Reboot", cmd: "systemctl reboot" },
            { icon: "󰐥", label: "Shut down", cmd: "systemctl poweroff" }
        ]
    })

    Process {
        id: lister
        stdout: StdioCollector {
            onStreamFinished: {
                launcher.listItems = text.split("\n").filter(l => l.length).map(l => {
                    const [label, cmd, cur, thumb] = l.split("\t");
                    return { label, cmd, current: cur === "1", thumb };
                });
                launcher.listLoading = false;
                // Start on the current choice.
                const cur = launcher.listItems.findIndex(r => r.current);
                if (cur >= 0 && search.text === "") launcher.selected = cur;
            }
        }
    }
    function loadList(args) {
        listItems = [];
        listLoading = true;
        lister.command = ["lyric-menu-list", ...args];
        lister.running = true;
    }

    // ---- results ---------------------------------------------------------------------

    readonly property var apps: DesktopEntries.applications.values.filter(e => !e.noDisplay)
    readonly property var top: path.length ? path[path.length - 1] : null
    readonly property string title: path.length === 0 ? "MENU"
        : typeof top === "string" ? top.toUpperCase() : top.label.toUpperCase()

    function rank(text, q) {
        const t = text.toLowerCase();
        if (t.startsWith(q)) return 100;
        if (t.split(/\s+/).some(w => w.startsWith(q))) return 70;
        if (t.includes(q)) return 50;
        return 0;
    }
    function appRows(q) {
        if (q === "")
            return apps.slice().sort((a, b) => ((counts[b.id] ?? 0) - (counts[a.id] ?? 0)) || a.name.localeCompare(b.name))
                       .map(e => ({ app: e }));
        return apps.map(e => {
            const extra = [e.genericName, e.comment, ...(e.keywords ?? [])].join(" ");
            const s = Math.max(rank(e.name, q), rank(extra, q) > 0 ? 20 : 0);
            return { e, s: s ? s + Math.min(counts[e.id] ?? 0, 30) : 0 };
        }).filter(r => r.s > 0).sort((a, b) => (b.s - a.s) || a.e.name.localeCompare(b.e.name)).map(r => ({ app: r.e }));
    }
    function filtered(rows, q) {
        if (q === "") return rows;
        return rows.map(r => ({ r, s: rank(r.label, q) })).filter(x => x.s > 0).sort((a, b) => b.s - a.s).map(x => x.r);
    }

    readonly property var results: {
        const q = search.text.trim().toLowerCase();
        let rows;
        if (path.length === 0) {
            if (q === "") rows = sections.map(s => ({ icon: s.icon, label: s.label, hint: s.hint, open: s.key }));
            else {
                // Top-level search: every menu item (tagged with its section), then apps.
                const items = [];
                for (const s of sections) if (s.key !== "apps")
                    for (const it of menu[s.key]) items.push(Object.assign({}, it, { hint: s.label.toLowerCase() }));
                rows = filtered(items, q).concat(appRows(q));
            }
        } else if (top === "apps") rows = appRows(q);
        else if (typeof top === "string") rows = filtered(menu[top], q);
        else rows = filtered(listItems, q);
        return rows;
    }
    onResultsChanged: if (selected >= results.length) selected = 0

    function activate(i) {
        const r = results[i];
        if (!r) return;
        if (r.app) {
            counts[r.app.id] = (counts[r.app.id] ?? 0) + 1;
            store.setText(JSON.stringify(counts));
            Panels.close();
            Quickshell.execDetached(["uwsm", "app", "--", r.app.id + ".desktop"]);
        } else if (r.open) {
            cameFromMenu = true;
            go(path.concat([r.open]));
        } else if (r.list) {
            go(path.concat([r]));
        } else if (r.cmd) {
            Panels.close();
            Quickshell.execDetached(["sh", "-c", r.cmd]);
        }
    }

    FileView {
        id: store
        path: Quickshell.env("HOME") + "/.local/state/lyric/launcher.json"
        printErrors: false
        onLoaded: { try { launcher.counts = JSON.parse(text()) } catch (e) {} }
    }

    // ---- view ------------------------------------------------------------------------

    MouseArea { anchors.fill: parent; onClicked: Panels.close() }

    Rectangle {
        id: card
        x: Math.round((launcher.width - width) / 2)
        y: Math.round(launcher.height * 0.28) + (launcher.shown ? 0 : -8)
        width: launcher.grid ? 900 : 620
        height: column.implicitHeight
        color: Theme.alpha(Theme.background, 0.82)
        border.width: 1
        border.color: Theme.alpha(Theme.foreground, 0.16)
        opacity: launcher.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

        MouseArea { anchors.fill: parent }   // clicks on the card don't close it

        Column {
            id: column
            width: parent.width

            // Where you are, in the Mond face: MENU, SETTINGS, WALLPAPER...
            Text {
                leftPadding: 20
                topPadding: 16
                text: launcher.title
                font { family: "Anurati"; pixelSize: 11; letterSpacing: 4 }
                color: Theme.alpha(Theme.foreground, 0.5)
            }

            TextInput {
                id: search
                width: parent.width
                focus: launcher.shown
                topPadding: 8
                bottomPadding: 16
                leftPadding: 20
                rightPadding: 20
                font { family: "Quicksand"; pixelSize: 24; weight: Font.Light; letterSpacing: 0.5 }
                color: Theme.foreground
                selectionColor: Theme.alpha(Theme.foreground, 0.25)
                cursorDelegate: Rectangle { width: 1; color: Theme.foreground }

                Text {
                    x: parent.leftPadding
                    y: parent.topPadding
                    visible: search.text === ""
                    text: launcher.path.length === 0 ? "search everything" : "search"
                    font: search.font
                    color: Theme.alpha(Theme.foreground, 0.32)
                }

                Keys.onPressed: event => {
                    const n = launcher.results.length;
                    const ctrl = event.modifiers & Qt.ControlModifier;
                    const step = launcher.grid ? launcher.gridColumns : 1;
                    const move = d => launcher.selected = n ? Math.max(0, Math.min(n - 1, launcher.selected + d)) : 0;
                    if (event.key === Qt.Key_Escape) Panels.close();
                    else if (launcher.grid && event.key === Qt.Key_Left) move(-1);
                    else if (launcher.grid && event.key === Qt.Key_Right) move(1);
                    else if (launcher.grid && (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J))) move(step);
                    else if (launcher.grid && (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K))) move(-step);
                    else if (event.key === Qt.Key_Backspace && search.text === "") launcher.back();
                    else if (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J) || event.key === Qt.Key_Tab)
                        launcher.selected = n ? (launcher.selected + 1) % n : 0;
                    else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K) || event.key === Qt.Key_Backtab)
                        launcher.selected = n ? (launcher.selected + n - 1) % n : 0;
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) launcher.activate(launcher.selected);
                    else return;
                    event.accepted = true;
                }
            }

            Rectangle { width: parent.width; height: 1; color: Theme.alpha(Theme.foreground, 0.08) }

            // Shows maxRows at a time; scrolls with the wheel and follows the keyboard selection.
            ListView {
                id: list
                visible: !launcher.grid
                width: parent.width
                height: visible ? Math.min(count, launcher.maxRows) * 46 : 0
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: launcher.results
                currentIndex: launcher.selected
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool current: index === launcher.selected
                    readonly property bool isApp: modelData.app !== undefined
                    width: list.width
                    height: 46

                    Rectangle {
                        anchors.fill: parent
                        color: Theme.alpha(Theme.foreground, row.current ? 0.07 : 0)
                        Behavior on color { ColorAnimation { duration: 90 } }
                    }
                    Rectangle { width: 2; height: parent.height; color: Theme.foreground; visible: row.current }

                    Item {
                        id: iconBox
                        anchors { left: parent.left; leftMargin: 20; verticalCenter: parent.verticalCenter }
                        width: 26; height: 26
                        IconImage {
                            anchors.fill: parent
                            visible: row.isApp
                            source: row.isApp ? Quickshell.iconPath(row.modelData.app.icon, "application-x-executable") : ""
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: !row.isApp
                            text: row.modelData.icon ?? ""
                            font { family: Theme.font; pixelSize: 17 }
                            color: Theme.foreground
                        }
                    }
                    Text {
                        id: label
                        anchors { left: iconBox.right; leftMargin: 14; verticalCenter: parent.verticalCenter }
                        text: row.isApp ? row.modelData.app.name : row.modelData.label
                        font { family: "Quicksand"; pixelSize: 15; weight: Font.Medium }
                        color: Theme.foreground
                    }
                    Text {
                        anchors { left: label.right; leftMargin: 14; right: parent.right; rightMargin: 20
                                  verticalCenter: parent.verticalCenter }
                        horizontalAlignment: Text.AlignRight
                        elide: Text.ElideRight
                        text: row.modelData.current ? "current"
                            : row.isApp ? (row.modelData.app.genericName || row.modelData.app.comment || "").toLowerCase()
                            : (row.modelData.open || row.modelData.list) ? (row.modelData.hint ?? "") + "  ›"
                            : (row.modelData.hint ?? "")
                        font { family: Theme.font; pixelSize: 11 }
                        color: Theme.alpha(Theme.foreground, row.modelData.current ? 0.85 : 0.4)
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: launcher.selected = row.index
                        onClicked: launcher.activate(row.index)
                    }
                }
            }

            // Wallpapers: three rows of 16:9 thumbnails at a time; scrolls like the list.
            GridView {
                id: wallGrid
                visible: launcher.grid
                x: 10
                width: parent.width - 20
                height: visible && count ? Math.min(Math.ceil(count / launcher.gridColumns), 3) * cellHeight + 20 : 0
                topMargin: 10
                bottomMargin: 10
                cellWidth: Math.floor(width / launcher.gridColumns)
                cellHeight: Math.round((cellWidth - 20) * 9 / 16) + 44
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: launcher.grid ? launcher.results : []
                currentIndex: launcher.selected
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, GridView.Contain)

                delegate: Item {
                    id: tile
                    required property var modelData
                    required property int index
                    readonly property bool current: index === launcher.selected
                    width: wallGrid.cellWidth
                    height: wallGrid.cellHeight

                    Rectangle {
                        id: frame
                        x: 10; y: 10
                        width: parent.width - 20
                        height: Math.round(width * 9 / 16)
                        color: Theme.alpha(Theme.foreground, 0.05)
                        border.width: tile.current ? 2 : 1
                        border.color: Theme.alpha(Theme.foreground, tile.current ? 1 : 0.16)

                        Image {
                            anchors { fill: parent; margins: tile.current ? 4 : 1 }
                            source: tile.modelData.thumb ? "file://" + tile.modelData.thumb : ""
                            sourceSize { width: 400; height: 225 }
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            opacity: status === Image.Ready ? (tile.current ? 1 : 0.7) : 0
                            Behavior on opacity { NumberAnimation { duration: 120 } }
                            Behavior on anchors.margins { NumberAnimation { duration: 90 } }
                        }
                    }
                    Text {
                        anchors { top: frame.bottom; topMargin: 8; left: frame.left; right: frame.right }
                        elide: Text.ElideRight
                        text: (tile.modelData.current ? "● " : "") + tile.modelData.label.toLowerCase()
                        font { family: Theme.font; pixelSize: 11 }
                        color: Theme.alpha(Theme.foreground, tile.current || tile.modelData.current ? 0.9 : 0.42)
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: launcher.selected = tile.index
                        onClicked: launcher.activate(tile.index)
                    }
                }
            }

            // Loading and empty states.
            Text {
                visible: launcher.results.length === 0
                width: parent.width
                padding: 20
                text: launcher.listLoading ? "loading" : search.text.trim() !== ""
                    ? "nothing matches \"" + search.text.trim() + "\"" : "nothing here"
                font { family: Theme.font; pixelSize: 12 }
                color: Theme.alpha(Theme.foreground, 0.45)
            }
        }
    }
}
