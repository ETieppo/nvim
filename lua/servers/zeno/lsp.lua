local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

lsp.record_lsp {
  cmd = {
    'zeno',
    'lsp',
  },
  filetypes = { lang_name },
  root_markers = {
    'zeno.package',
    'main.zeno',
    '.git',
  },
}
