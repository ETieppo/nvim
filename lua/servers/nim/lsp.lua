local lsp = require 'core.lsp.registry'

lsp.record_lsp {
  cmd = { 'nimlangserver' },
  filetypes = { 'nim' },
  root_markers = { 'config.nims', 'nim.cfg', '.git' },
  deps = {
    {
      cmd = 'nimlangserver',
      depends_on = 'nimble',
      install_command = 'nimble install -y nimlangserver',
      push_to_path = '.nimble/bin',
    },
  },
}
