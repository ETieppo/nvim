local lsp = require 'core.lsp.registry'

lsp.record_lsp {
  cmd = {
    'fortls',
    '--notify_init',
    '--hover_signature',
    '--hover_language=fortran',
    '--use_signature_help',
  },
  filetypes = { 'fortran' },
  root_markers = { '.fortls', 'fpm.toml', '.git' },
}
