//@ pragma IconTheme WhiteSur-dark
//@ pragma Env QS_APP_ID=lyric.settings
// System Settings, a macOS Tahoe copy. Run with `lyric-settings [PANE]` (single instance: a second
// launch focuses this window and switches pane over IPC: `qs -c settings ipc call settings open sound`).
// SettingsView.qml draws everything; this file owns the window and runs ~/.local/bin/lyric-settings-data.
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root

    property var store: ({})
    readonly property var live: ["sound", "bluetooth", "wifi", "network", "notifications", "energy", "appearance", "stats", "mixer", "awake"]

    // ---- lyric-settings-data jobs ------------------------------------------------------------
    Component {
        id: job
        Process {
            id: p
            property string key
            property var done: null
            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        const o = JSON.parse(text);
                        const s = Object.assign({}, root.store);
                        s[p.key] = o;
                        root.store = s;
                    } catch (e) {}
                }
            }
            stderr: StdioCollector { onStreamFinished: if (text.trim()) console.warn("lyric-settings-data:", text.trim()) }
            onExited: { if (p.done) p.done(); p.destroy() }
        }
    }
    function start(cmd, key, done) {
        const p = job.createObject(root, { command: cmd, key: key, done: done || null });
        p.running = true;
    }

    property var fetching: ({})
    function fetch(key) {
        if (fetching[key]) return;
        fetching[key] = true;
        start(["lyric-settings-data", "get", key], key, () => delete root.fetching[key]);
    }

    // One change per control at a time; a slider dragged faster than wpctl keeps only the latest value.
    property var busy: ({})
    property var pending: ({})
    function act(args) {
        const k = args.slice(0, args[0] === "sound" ? 3 : 2).join(" ");
        pending[k] = args;
        if (!busy[k]) flush(k);
    }
    function flush(k) {
        const a = pending[k];
        if (!a) return;
        delete pending[k];
        busy[k] = true;
        start(["lyric-settings-data", "set"].concat(a), a[0], () => { delete root.busy[k]; root.flush(k) });
    }

    Component.onCompleted: { fetch("about"); fetch("appearance") }

    // ---- window ------------------------------------------------------------------------------
    FloatingWindow {
        id: win
        title: "System Settings"
        implicitWidth: 715
        implicitHeight: 620
        minimumSize: Qt.size(715, 460)
        color: "transparent"
        visible: true
        onVisibleChanged: if (!visible) Qt.quit()

        SettingsView {
            id: view
            anchors.fill: parent
            focus: true
            store: root.store
            onRefresh: key => root.fetch(key)
            onAct: args => root.act(args)
            onCloseRequested: Qt.quit()
            onMoveRequested: win.startSystemMove()
            onZoomRequested: Quickshell.execDetached(["hyprctl", "dispatch",
                'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })'])
        }
    }

    Timer {   // keep live panes current (volume changed elsewhere, VPN dropped, ...)
        interval: 3000
        repeat: true
        running: root.live.includes(view.current?.key ?? "")
        onTriggered: root.fetch(view.current.key)
    }

    IpcHandler {
        target: "settings"
        function open(pane: string): void {
            if (pane && view.all.some(p => p.id === pane)) view.go(pane);
        }
        function pane(): string { return view.pane }
    }
}
