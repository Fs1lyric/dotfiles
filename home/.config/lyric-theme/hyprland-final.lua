-- Loaded after looknfeel.lua, so it wins over the mac look: square, tight, no shadow,
-- snappy short animations for a keyboard-first desktop.
hl.config({
  general = {
    gaps_in = 4,
    gaps_out = 8,
    border_size = 2,
  },
  decoration = {
    rounding = 0,
    shadow = { enabled = false },
  },
  -- Keyboard mode is snappy: short ease-out motion (~100-200 ms), no bouncy mac spring.
  animations = { enabled = true },
})

-- Overrides every leaf looknfeel.lua animates for mac mode. Speed is in 100 ms units.
hl.curve("snap", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.animation({ leaf = "global", enabled = true, speed = 2, bezier = "snap" })
hl.animation({ leaf = "border", enabled = true, speed = 1.5, bezier = "snap" })
hl.animation({ leaf = "windows", enabled = true, speed = 2, bezier = "snap" })
-- Window open/close is the one mac thing kept here: a scale-up from ~85% with
-- the fade riding along, ~200 ms, decelerating hard and never overshooting.
-- Everything else stays snappy.
hl.curve("macOpen", { type = "bezier", points = { { 0.16, 0.9 }, { 0.22, 1 } } })
hl.curve("macClose", { type = "bezier", points = { { 0.4, 0 }, { 0.7, 0.35 } } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.0, bezier = "macOpen", style = "popin 85%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.3, bezier = "macClose", style = "popin 92%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.6, bezier = "macOpen" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.1, bezier = "macClose" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 1.8, bezier = "snap" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "snap", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 1.5, bezier = "snap" })
hl.animation({ leaf = "layers", enabled = true, speed = 1.5, bezier = "snap" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 1.5, bezier = "snap", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.2, bezier = "snap", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.5, bezier = "snap" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.2, bezier = "snap" })

-- Dark glass: the bar is see-through and Hyprland blurs what is behind it.
hl.layer_rule({ match = { namespace = "qs-lum-.*" }, blur = true, ignore_alpha = 0.05 })

-- Keyboard-mode keys: Super+Alt+B hides the bar, Super+Ctrl+M goes back to mac mode.
o.bind("SUPER + ALT + B", "Toggle the top bar", "qs -c luminescent ipc call bar toggle")

