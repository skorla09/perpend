local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true

-- Cursor line
opt.cursorline = true

-- Tabs and indentation
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.autoindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- Appearance
opt.termguicolors = true
opt.signcolumn = "yes"
opt.showmode = false -- Already shown by lualine

-- Performance
opt.updatetime = 250
opt.timeoutlen = 300

-- Clipboard
opt.clipboard = "unnamedplus"

-- Swap and backup files
opt.swapfile = false
opt.backup = false

-- Undo history
local undo_dir = vim.fn.stdpath("data") .. "/undo"
vim.fn.mkdir(undo_dir, "p")
opt.undodir = undo_dir
opt.undofile = true

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Shell
-- Keep Neovim's default of `$SHELL` (or `sh` when unset) so `:!` and
-- `:terminal` use the user's shell. Only fall back when the configured
-- shell cannot be executed.
local shell = vim.fn.split(vim.o.shell)[1] or ""
if shell == "" or vim.fn.executable(shell) ~= 1 then
  local fallback = vim.fn.exepath("bash")
  vim.o.shell = fallback ~= "" and fallback or "sh"
end
