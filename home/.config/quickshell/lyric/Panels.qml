pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Which pop-up panel is open ("control", "power", "launcher", "spotlight", "applemenu", ... or ""), and on which screen.
// Keybinds drive it with `qs -c lyric ipc call panel toggle control`.
Singleton {
    id: panels

    property string open: ""
    property ShellScreen screen: null

    function toggle(name) {
        if (open === name) { open = ""; return; }
        const mon = Hyprland.focusedMonitor?.name;
        screen = Quickshell.screens.find(s => s.name === mon) ?? Quickshell.screens[0];
        open = name;
    }
    function close() { open = "" }

    IpcHandler {
        target: "panel"
        function toggle(name: string): void { panels.toggle(name) }
        function close(): void { panels.close() }
    }
}
