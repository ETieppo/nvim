local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

lsp.record_lsp {
  cmd = { 'perlnavigator' },
  filetypes = { lang_name },
  root_markers = { 'cpanfile', 'Makefile.PL', 'Build.PL', 'dist.ini', '.git' },
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun add -g perlnavigator-server',
    },
  },
}
