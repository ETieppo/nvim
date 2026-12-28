local lsp = require 'core.lsp.registry'

lsp.record_lsp {
  cmd = { 'lake', 'serve', '--' },
  filetypes = { 'lean' },
  root_markers = {
    'lakefile.toml',
    'lakefile.lean',
    'lean-toolchain',
    '.git',
  },
}
