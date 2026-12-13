local lsp = require 'core.lsp.registry'

lsp.record_lsp {
  cmd = { 'fennel-ls' },
  filetypes = { 'fennel' },
  root_markers = { 'flsproject.fnl', '.git' },
}
