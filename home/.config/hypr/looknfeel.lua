-- Your looknfeel overrides. Loaded after the Fluidity defaults.

-- macOS Terminal-style blur (2026-11-25): the wallpaper shows through as soft shapes, no tint
-- (brightness/contrast 1 keep its real colours; the user hates a dark tint).
hl.config({
  decoration = {
    blur = { enabled = true, size = 5, passes = 2, noise = 0.008, contrast = 1.0, brightness = 1.0, vibrancy = 0.22, vibrancy_darkness = 0.2, popups = true },
  },
})


-- Files (Nautilus) is frosted, not faded (2026-11-28): its own GTK stylesheet
-- (~/.local/share/files-blur/gtk.css, loaded through the files-blur launcher) makes the
-- window see-through, so the blur above does the work and icons and text stay solid.
-- A window opacity on top of that would fade the contents too.
o.window("^org\\.gnome\\.Nautilus$", { tag = "-default-opacity" })
o.window("^org\\.gnome\\.Nautilus$", { opacity = "1 1" })

-- Keep both Search browser builds fully opaque, including their page contents.
local search = "^(app\\.searchbrowser\\.Search|io\\.github\\.fs1lyric\\.Search)$"
o.window(search, { tag = "-default-opacity" })
o.window(search, { opacity = "1 override 1 override" })

-- Obsidian: keep notes and graph fully opaque.
local obsidian = "^(md\\.obsidian\\.Obsidian|obsidian|Obsidian)$"
o.window(obsidian, { tag = "-default-opacity" })
o.window(obsidian, { opacity = "1 override 1 override" })

-- Let a lone window use the full workspace width.
hl.config({ layout = { single_window_aspect_ratio = { 0, 0 } } })

-- >>> lyric-settings (System Settings writes this block)
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 1.25, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 1.3, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 1.2, bezier = "easeOutQuint", style = "popin 94%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 0.6, bezier = "linear", style = "popin 94%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 0.86, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 0.73, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 1, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 1.2, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 1.1, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 0.75, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 0.9, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 0.69, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.1, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 1.2, bezier = "easeOutQuint", style = "slidevert" })
-- <<< lyric-settings
