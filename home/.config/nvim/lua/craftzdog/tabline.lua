local M = {}

-- Constants
local SOLID_LEFT_ARROW = "" -- nf-ple-lower_right_triangle (U+e0ba)
local SOLID_RIGHT_ARROW = "" -- nf-ple-lower_left_triangle (U+e0b8)
local MAX_NAME_LENGTH = 20
local TRUNCATE_TO = 17

---Read one attribute off a highlight group, following links.
---@param name string
---@param attr "fg"|"bg"
---@return integer|nil
local function hl_attr(name, attr)
	local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
	if not ok then
		return nil
	end
	return hl[attr]
end

---First attribute that any of these groups defines.
---@param specs table[] list of { group, attr }
---@param fallback integer
---@return integer
local function first_hl(specs, fallback)
	for _, spec in ipairs(specs) do
		local value = hl_attr(spec[1], spec[2])
		if value then
			return value
		end
	end
	return fallback
end

---Setup highlight groups for the tabline.
---
---craftzdog's original read the solarized-osaka palette directly. These colours
---are derived from the active colourscheme's own highlight groups instead, so
---the tabline follows whatever `fluidity-theme` sets rather than being pinned to
---one colourscheme.
function M.setup()
	-- Accent for the active tab, in order of preference. Every colourscheme
	-- defines at least one of these.
	local accent = first_hl({
		{ "Special", "fg" },
		{ "Function", "fg" },
		{ "Statement", "fg" },
		{ "Identifier", "fg" },
	}, 0xe6c384)

	-- Text drawn on the accent. Prefer a real background colour from the theme,
	-- but Normal/NormalFloat have theirs stripped by plugin/after/transparency.lua
	-- for the glass terminal, so StatusLine and TabLine come first — those keep
	-- theirs. With nothing to read, pick black or white by the accent's own
	-- luminance so the label stays legible whatever the theme.
	local on_accent = first_hl({
		{ "StatusLine", "bg" },
		{ "TabLine", "bg" },
		{ "Normal", "bg" },
		{ "NormalFloat", "bg" },
	}, nil) or (function()
		local r = math.floor(accent / 65536) % 256
		local g = math.floor(accent / 256) % 256
		local b = accent % 256
		-- Rec. 709 luma
		return (2126 * r + 7152 * g + 722 * b) / 10000 > 140 and 0x000000 or 0xffffff
	end)()

	-- A surface one step up from the background for the inactive tabs.
	local surface = first_hl({
		{ "CursorLine", "bg" },
		{ "Visual", "bg" },
		{ "Pmenu", "bg" },
	}, 0x1b1f23)

	local muted = first_hl({
		{ "Normal", "fg" },
		{ "Comment", "fg" },
	}, 0xc8c8c8)

	-- Active tab: accent background, background-coloured text
	vim.api.nvim_set_hl(0, "TabLineActive", {
		fg = on_accent,
		bg = accent,
		bold = true,
	})

	-- Inactive tab: surface background, normal text
	vim.api.nvim_set_hl(0, "TabLineInactive", {
		fg = muted,
		bg = surface,
	})

	-- Separators carry the tab's background as their foreground, over nothing,
	-- which is what gives the powerline triangles their shape on a glass
	-- terminal.
	vim.api.nvim_set_hl(0, "TabLineSepActive", {
		fg = accent,
		bg = "NONE",
	})

	vim.api.nvim_set_hl(0, "TabLineSepInactive", {
		fg = surface,
		bg = "NONE",
	})

	-- Fill area (transparent)
	vim.api.nvim_set_hl(0, "TabLineFill", {
		bg = "NONE",
	})
end

---Get file icon using MiniIcons with fallback
---@param filename string
---@return string icon, string hl
local function get_icon(filename)
	if MiniIcons and MiniIcons.get then
		return MiniIcons.get("file", filename)
	end
	return "", "Normal"
end

---Get display name for a buffer
---@param bufnr number
---@return string name, string icon
local function get_buf_info(bufnr)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local buftype = vim.bo[bufnr].buftype
	local filetype = vim.bo[bufnr].filetype

	-- Handle special buffer types
	if buftype == "terminal" then
		return "[Terminal]", ""
	end

	if filetype == "oil" then
		local dir = bufname:gsub("^oil://", "")
		dir = vim.fn.fnamemodify(dir, ":~")
		if #dir > MAX_NAME_LENGTH then
			dir = "…" .. dir:sub(-TRUNCATE_TO)
		end
		return dir, ""
	end

	if bufname == "" then
		return "[No Name]", ""
	end

	local filename = vim.fn.fnamemodify(bufname, ":t")
	local icon = get_icon(filename)

	-- Truncate long filenames
	if #filename > MAX_NAME_LENGTH then
		filename = filename:sub(1, TRUNCATE_TO) .. "…"
	end

	return filename, icon
end

---Render a single tab
---@param tabnr number
---@param is_active boolean
---@return string
local function render_tab(tabnr, is_active)
	local buflist = vim.fn.tabpagebuflist(tabnr)
	local winnr = vim.fn.tabpagewinnr(tabnr)
	local bufnr = buflist[winnr]

	if not bufnr then
		return ""
	end

	local filename, icon = get_buf_info(bufnr)
	local modified = vim.bo[bufnr].modified

	-- Build the tab content
	local title = "   " .. icon .. " " .. filename
	if modified then
		title = "   [+] " .. icon .. " " .. filename
	end
	title = title .. "   "

	-- Select highlight groups based on active state
	local tab_hl = is_active and "%#TabLineActive#" or "%#TabLineInactive#"
	local sep_hl = is_active and "%#TabLineSepActive#" or "%#TabLineSepInactive#"

	-- Build clickable tab with separators
	return string.format(
		"%%%dT%s%s%s%s%s%s%%T",
		tabnr,
		sep_hl,
		SOLID_LEFT_ARROW,
		tab_hl,
		title,
		sep_hl,
		SOLID_RIGHT_ARROW
	)
end

---Render the complete tabline
---@return string
function M.render()
	local ok, result = pcall(function()
		local parts = {}
		local current_tab = vim.fn.tabpagenr()
		local tab_count = vim.fn.tabpagenr("$")

		for tabnr = 1, tab_count do
			local is_active = tabnr == current_tab
			parts[#parts + 1] = render_tab(tabnr, is_active)
		end

		return table.concat(parts) .. "%#TabLineFill#"
	end)

	if not ok then
		return "%#TabLineFill#"
	end
	return result
end

return M
