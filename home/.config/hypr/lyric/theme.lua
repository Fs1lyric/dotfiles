-- Colours from the frozen theme (~/.config/lyric-theme).
local theme = os.getenv("HOME") .. "/.config/lyric-theme/"
for _, name in ipairs({ "gum_env.lua", "hyprland.lua" }) do
  if io.open(theme .. name, "r") then
    dofile(theme .. name)
  end
end
-- hyprland-final.lua is loaded at the very end of ~/.config/hypr/hyprland.lua so it can override looknfeel.lua.
