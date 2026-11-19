//@ pragma IconTheme WhiteSur-dark
// Lyric shell: bar, notifications, volume/brightness OSD, control center and
// power menu. Run with `qs -c lyric`; keybinds talk to it over `qs -c lyric ipc`.
// Lock, idle, screenshots and wallpaper are hyprlock, hypridle, grim+slurp and awww.
import Quickshell

ShellRoot {
    Variants {
        model: Quickshell.screens
        Bar {}
    }
    NotificationPopups {}
    Osd {}
    ControlCenter {}
    PowerMenu {}
    Launcher {}
    Spotlight {}
    MacDialogs {}
    WallpaperPicker {}
    ThemePicker {}
}
