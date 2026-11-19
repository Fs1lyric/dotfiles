-- App launcher (qs -c lyric Launcher.qml), shell panels (qs -c lyric), capture, notifications and toggles.
local menu = "qs -c lyric ipc call launcher toggle menu"
local apps = "qs -c lyric ipc call launcher toggle apps"

o.bind("SUPER + SPACE", "Menu", menu)
o.bind("SUPER + ALT + SPACE", "Apps", apps)
o.bind("SUPER + SHIFT + code:201", "Apps", apps)
o.bind("SUPER + ESCAPE", "Power menu", "qs -c lyric ipc call panel toggle power")
o.bind("XF86PowerOff", "Power menu", "qs -c lyric ipc call panel toggle power", { locked = true })
o.bind("SUPER + CTRL + SPACE", "Wallpaper switcher", "qs -c lyric ipc call wallpaper toggle")
-- Theme picker (lyric-theme, ~/claude/luminescent). Quick settings stays on Super+Ctrl+A / B / W.
o.bind("SUPER + SHIFT + CTRL + SPACE", "Theme picker", "qs -c lyric ipc call themepicker toggle")
o.bind("SUPER + K", "Keybindings", "lyric-util keys")
o.bind("SUPER + ALT + K", "Tmux keybindings", "lyric-util tmux-keys")
o.bind("SUPER + CTRL + E", "Emojis", "lyric-shell emoji")
o.bind("SUPER + PERIOD", "Emojis", "lyric-shell emoji")
o.bind("SUPER + SEMICOLON", "Emojis", "lyric-shell emoji")

if o.cmd_present("omacalc") then
  o.bind("SUPER + CTRL + Q", "Calculator", "omacalc")
  o.bind("XF86Calculator", "Calculator", "omacalc")
end

-- Shell panels (qs -c lyric).
o.bind("SUPER + CTRL + A", "Quick settings", "qs -c lyric ipc call panel toggle control")
o.bind("SUPER + CTRL + B", "Quick settings", "qs -c lyric ipc call panel toggle control")
o.bind("SUPER + CTRL + W", "Quick settings", "qs -c lyric ipc call panel toggle control")
o.bind("SUPER + CTRL + ALT + D", "Dashboard", "qs -c lyric ipc call panel toggle control")
o.bind("SUPER + CTRL + P", "Power", "qs -c lyric ipc call panel toggle power")

-- Notifications.
o.bind("SUPER + comma", "Clear notifications", "qs -c lyric ipc call notifications clear")
o.bind("SUPER + SHIFT + comma", "Clear notifications", "qs -c lyric ipc call notifications clear")
o.bind("SUPER + ALT + comma", "Notifications sidebar", "qs -c lyric ipc call panel toggle control")
o.bind("SUPER + SHIFT + ALT + comma", "Notifications sidebar", "qs -c lyric ipc call panel toggle control")
o.bind("SUPER + CTRL + comma", "Do not disturb", "qs -c lyric ipc call notifications toggleDnd")

-- Window look toggles.
o.bind("SUPER + BACKSPACE", "Toggle window transparency", "lyric-window transparency")
o.bind("SUPER + SHIFT + BACKSPACE", "Toggle window gaps", "lyric-window toggle window-no-gaps")
o.bind("SUPER + CTRL + BACKSPACE", "Toggle single-window square aspect", "lyric-window toggle single-window-aspect-ratio")
o.bind("SUPER + CTRL + I", "Toggle idle lock", "lyric-shell caffeine toggle")
o.bind("SUPER + CTRL + N", "Toggle nightlight", "lyric-util nightlight")

-- Capture.
o.bind("PRINT", "Screenshot", "lyric-shell screenshot region")

-- Reminders and quick info.
o.bind("SUPER + CTRL + R", "Set reminder", "lyric-util remind")
o.bind("SUPER + CTRL + ALT + R", "Show reminders", "lyric-util reminders")
o.bind("SUPER + SHIFT + CTRL + R", "Clear reminders", "lyric-util clear-reminders")
o.bind("SUPER + CTRL + ALT + T", "Show time", "lyric-util time")
o.bind("SUPER + CTRL + ALT + W", "Show weather", "lyric-util weather")

-- Cursor zoom.
o.bind("SUPER + CTRL + Z", "Zoom in", function()
  local zoom = hl.get_config("cursor.zoom_factor") or 1
  hl.config({ cursor = { zoom_factor = zoom + 1 } })
end)
o.bind("SUPER + CTRL + ALT + Z", "Reset zoom", function()
  hl.config({ cursor = { zoom_factor = 1 } })
end)

o.bind("SUPER + CTRL + L", "Lock system", "loginctl lock-session")
