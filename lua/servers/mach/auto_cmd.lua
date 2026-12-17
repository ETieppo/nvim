local lang_name = require('utils.helpers').get_this_directory_name()

local INDENT_WIDTH = 4

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('mach-buffer-options', { clear = true }),
  pattern = lang_name,
  callback = function(args)
    local options = vim.bo[args.buf]
    options.commentstring = '# %s'
    options.expandtab = true
    options.shiftwidth = INDENT_WIDTH
    options.softtabstop = INDENT_WIDTH
    options.tabstop = INDENT_WIDTH
  end,
})
