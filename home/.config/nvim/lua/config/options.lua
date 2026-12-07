-- Options are automatically loaded before lazy.nvim startup.
require("config.remote_clipboard").setup()

vim.g.autoformat = false

-- craftzdog's options, ported from https://github.com/craftzdog/dotfiles
-- (dot_config/nvim/lua/craftzdog/config/options.lua). LazyVim already sets
-- most of his file; only the lines that differ from LazyVim's defaults are
-- kept here.
vim.opt.relativenumber = true -- Relative line numbers
vim.opt.cursorline = true -- Highlight the current line
vim.opt.scrolloff = 10 -- Keep 10 lines above/below the cursor
vim.opt.sidescrolloff = 8 -- Keep 8 columns left/right of the cursor
vim.opt.showmatch = true -- Highlight matching brackets
vim.opt.matchtime = 2 -- How long to show the matching bracket
vim.opt.cmdheight = 0 -- Hide the command line when it is not in use
vim.opt.pumheight = 10 -- Popup menu height
vim.opt.pumblend = 10 -- Popup menu transparency
vim.opt.winborder = "rounded" -- Default border for floating windows
vim.opt.swapfile = false -- No swap files
vim.opt.updatetime = 300 -- Faster CursorHold
vim.opt.timeoutlen = 500 -- Key sequence timeout
vim.opt.ttimeoutlen = 0 -- Key code timeout
vim.opt.mouse = "" -- Keyboard only
vim.opt.iskeyword:append("-") -- Treat a dash as part of a word
vim.opt.path:append("**") -- Search subdirectories with :find
vim.opt.wildignore:append({ "*/node_modules/*", "*.o", "*.obj", "*.pyc", "*.class", "*.jar" })
vim.opt.wildmode = "longest:full,full"
vim.opt.fillchars:append("diff:╱") -- Diagonal fill in diffs

-- Block cursor in normal mode, thin bar in insert.
vim.opt.guicursor =
  "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50,a:blinkwait700-blinkoff400-blinkon250-Cursor/lCursor,sm:block-blinkwait175-blinkoff150-blinkon175"
