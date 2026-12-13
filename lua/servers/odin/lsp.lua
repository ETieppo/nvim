local lsp = require 'core.lsp.registry'

lsp.record_lsp {
  cmd = { 'ols' },
  filetypes = { 'odin' },
  root_markers = { 'ols.json', '.git' },
}
