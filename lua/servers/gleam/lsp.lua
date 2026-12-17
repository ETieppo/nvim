local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

lsp.record_lsp {
  cmd = { 'gleam', 'lsp' },
  filetypes = { lang_name },
  root_markers = { 'gleam.toml', '.git' },
}
