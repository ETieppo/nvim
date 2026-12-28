local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

lsp.record_lsp {
  cmd = { 'moon-lsp', '--stdio' },
  filetypes = { lang_name },
  root_markers = {
    'moon.work',
    'moon.mod',
    'moon.mod.json',
    '.git',
  },
  deps = {
    { cmd = 'moon' },
  },
}
