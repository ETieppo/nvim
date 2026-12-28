vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

vim.o.number = true
vim.o.mouse = ''
vim.o.showmode = false
vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.o.updatetime = 250
vim.o.inccommand = 'split'
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.confirm = true
vim.o.cmdheight = 0
vim.o.background = 'dark'
vim.o.formatoptions = (vim.o.formatoptions:gsub('[cro]', ''))

vim.opt.sessionoptions:remove 'blank'
vim.opt.signcolumn = 'yes'
vim.opt.textwidth = 80
vim.opt.colorcolumn = '+1'
vim.opt.laststatus = 3
vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.virtualedit = 'onemore'
vim.opt.termguicolors = true
vim.opt.showbreak = '↪ '
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.relativenumber = true
vim.opt.listchars = { tab = '  ', trail = '·', nbsp = '␣' }
vim.opt.fillchars:append 'eob: '
vim.opt.shortmess:append 'W'
-- vim.opt.messagesopt:append 'timeout:4000'

vim.cmd 'autocmd BufRead,BufNewFile *.hurl setfiletype sh'
vim.cmd.colorscheme 'dragonfruit'

vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

if vim.env.SSH_TTY then
  local osc52 = require 'vim.ui.clipboard.osc52'
  vim.g.clipboard = {
    name = 'OSC 52',
    copy = {
      ['+'] = osc52.copy '+',
      ['*'] = osc52.copy '*',
    },
    paste = {
      ['+'] = osc52.paste '+',
      ['*'] = osc52.paste '*',
    },
  }
end

require 'loader'
