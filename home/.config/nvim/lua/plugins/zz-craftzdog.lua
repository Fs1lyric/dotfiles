-- craftzdog's Neovim look, ported onto LazyVim.
-- Source: https://github.com/craftzdog/dotfiles (dot_config/nvim)
--
-- Structure only: the tabline, statusline, split headers and inline
-- diagnostics. The colourscheme is NOT set here, so Neovim follows
-- lua/plugins/theme.lua (the symlink into the Fluidity theme system) and
-- `fluidity-theme set` changes the editor along with the desktop.
--
-- The file is still named "zz-" so that anything it does override lands after
-- that symlink, which lazy imports alphabetically.

local tabline = "craftzdog.tabline"

return {
  -- His tabline replaces bufferline: one entry per tabpage, powerline
  -- triangles, the theme's accent on the active tab, transparent fill.
  { "akinsho/bufferline.nvim", enabled = false },
  {
    -- Virtual spec, same pattern as theme-hotreload.lua: no repo to clone, it
    -- just needs a slot to run in. Priority below the colourscheme's 1000 so
    -- the colours exist by the time the tab highlights are derived.
    name = "craftzdog-tabline",
    dir = vim.fn.stdpath("config"),
    lazy = false,
    priority = 100,
    config = function()
      local ok, tl = pcall(require, tabline)
      if not ok then
        return
      end
      tl.setup()
      vim.o.showtabline = 1
      vim.o.tabline = "%!v:lua.require('" .. tabline .. "').render()"
      -- Re-derive the tab colours whenever the colourscheme changes, so the
      -- tabline follows the theme hot-reload instead of going stale.
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("craftzdog_tabline", { clear = true }),
        callback = function()
          pcall(tl.setup)
        end,
      })
    end,
  },

  -- Floating filename header in the top-right of every split.
  {
    "b0o/incline.nvim",
    event = "VeryLazy",
    opts = {
      window = {
        margin = { vertical = 0, horizontal = 1 },
        zindex = 10,
      },
      hide = {
        cursorline = "smart",
      },
      render = function(props)
        local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
        if filename == "" then
          filename = "[No Name]"
        end
        if vim.bo[props.buf].modified then
          filename = "[+] " .. filename
        end

        local icon, hl = require("mini.icons").get("file", filename)
        return { { icon, group = hl }, { " " }, { filename } }
      end,
    },
  },

  -- Statusline: mode, branch, project root, pretty path, diagnostics, diff.
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local icons = LazyVim.config.icons

      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        theme = "auto",
        globalstatus = true,
        refresh = {
          events = {
            "WinEnter",
            "BufEnter",
            "BufWritePost",
            "SessionLoadPost",
            "FileChangedShellPost",
            "VimResized",
            "Filetype",
            "CursorMoved",
            "CursorMovedI",
            "ModeChanged",
            "RecordingEnter",
            "RecordingLeave",
          },
        },
      })

      opts.sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch" },
        lualine_c = {
          LazyVim.lualine.root_dir(),
          { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
          {
            LazyVim.lualine.pretty_path({
              length = 0,
              relative = "cwd",
              modified_hl = "MatchParen",
              directory_hl = "",
              filename_hl = "Bold",
              modified_sign = "",
              readonly_icon = " 󰌾 ",
            }),
          },
        },
        lualine_x = {
          {
            function()
              return "󰑋 " .. vim.fn.reg_recording()
            end,
            cond = function()
              return vim.fn.reg_recording() ~= ""
            end,
            color = function()
              return { fg = Snacks.util.color("DiagnosticError"), gui = "bold" }
            end,
          },
          {
            "diagnostics",
            symbols = {
              error = icons.diagnostics.Error,
              warn = icons.diagnostics.Warn,
              info = icons.diagnostics.Info,
              hint = icons.diagnostics.Hint,
            },
          },
          {
            "diff",
            symbols = {
              added = icons.git.added,
              modified = icons.git.modified,
              removed = icons.git.removed,
            },
            source = function()
              local gitsigns = vim.b.gitsigns_status_dict
              if gitsigns then
                return {
                  added = gitsigns.added,
                  modified = gitsigns.changed,
                  removed = gitsigns.removed,
                }
              end
            end,
          },
        },
        lualine_y = {
          { "progress", separator = " ", padding = { left = 1, right = 1 } },
        },
        lualine_z = {
          { "location", padding = { left = 1, right = 1 } },
        },
      }

      return opts
    end,
  },

  -- Inline diagnostics at the end of the line, the way the screenshot shows
  -- them: "Type 'number' is not assignable to type (ts: 2322)".
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        virtual_text = {
          spacing = 4,
          source = "if_many",
          prefix = "●",
          format = function(diagnostic)
            -- Pyright and Ruff emit multi-line messages (the "is not assignable"
            -- detail line, Ruff's "help:" suggestion). End-of-line virtual text
            -- is a single line, so flatten the message and trim it to something
            -- that still fits beside the code. The full text is still there on
            -- <leader>cd and in Trouble.
            -- Pyright indents its detail lines with U+00A0, which Lua's %s
            -- class does not match, so turn those into plain spaces first.
            local message = diagnostic.message
              :gsub("\194\160", " ")
              :gsub("%s+", " ")
              :gsub("^%s*(.-)%s*$", "%1")
            if vim.fn.strcharlen(message) > 120 then
              message = vim.fn.strcharpart(message, 0, 119) .. "…"
            end

            local source = diagnostic.source
            local code = diagnostic.code
            if source and code then
              return string.format("%s (%s: %s)", message, source, code)
            elseif source then
              return string.format("%s (%s)", message, source)
            end
            return message
          end,
        },
      },
    },
  },
}
