-- Your autostart, on top of Fluidity's (shell, idle, wallpaper, clipboard). Carried over from your old setup.

-- The disk unlocks via the TPM and SDDM logs in automatically, so lock first: hyprlock is the password screen.
o.exec_on_start("fluidity-lock")

-- Re-apply the cursor theme at login.
o.exec_on_start([[sh -c 'hyprctl setcursor "$(gsettings get org.gnome.desktop.interface cursor-theme | tr -d \')" 24']])

-- Proton VPN in the tray, auto-connecting.
o.launch_on_start("protonvpn-app --start-minimized")

-- Toolkit daemon (System Settings > Toolkit): screenshot editor, shelf, switcher...
o.launch_on_start("env QT_SCALE_FACTOR=1.25 QS_APP_ID=lyric.toolkit qs -c toolkit")

-- Screen time for the second-brain dashboard (ActivityWatch, Wayland build, no tray).
o.exec_on_start("awatcher --no-tray")
