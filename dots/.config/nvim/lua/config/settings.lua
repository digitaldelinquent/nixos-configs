vim.cmd.colorscheme("catppuccin")
vim.opt.termguicolors = true
vim.api.nvim_set_hl(0, "Normal", { ctermbg=None })

vim.g.netrw_banner=0

vim.opt.number = true

-- Show file stats
vim.opt.ruler = true

-- Blink cursor on error instead of beeping (grr)
vim.opt.visualbell = true

vim.opt.cursorline = true
vim.opt.cursorcolumn = true

vim.opt.encoding = "utf-8"

-- Yank and paste through the system clipboard
vim.opt.clipboard = "unnamedplus"

-- Whitespace
vim.opt.wrap = false
vim.opt.textwidth = 79
vim.opt.formatoptions = "tcqrn1"
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.shiftround = true
vim.opt.softtabstop = 4
vim.opt.expandtab = true

-- Cursor motion
vim.opt.scrolloff = 3
vim.opt.sidescrolloff = 3
vim.opt.backspace = {"indent", "eol", "start"}

-- Rendering
vim.opt.ttyfast = true

-- Searching
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.showmatch = true
