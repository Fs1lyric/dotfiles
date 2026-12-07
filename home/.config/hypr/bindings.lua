-- Your bindings overrides. Loaded after the Fluidity defaults.
-- o.bind("SUPER + R", "Something", "my-command")   -- Super+R and Super+Y are left free for you

-- Replace the default editor shortcut with VSCodium.
hl.unbind("SUPER + Z")
o.bind("SUPER + Z", "VSCodium", o.launch("/home/lyric/.local/bin/codium --reuse-window"))

-- Place the browser on a workspace without any apps.
hl.unbind("SUPER + B")
o.bind("SUPER + B", "Browser on empty workspace", "/home/lyric/.local/bin/zen-empty-workspace.py")

-- Jarvis: SUPER+Y opens the one-line prompt bar, SUPER+SHIFT+J the full REPL.
o.bind("SUPER + Y", "Jarvis prompt", "/home/lyric/.local/bin/jarvis-bar")
o.bind("SUPER + SHIFT + J", "Jarvis REPL", o.launch("ghostty --title=jarvis -e /home/lyric/.local/bin/jarvis"))
