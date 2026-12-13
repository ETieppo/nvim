local lsp = require 'core.lsp.registry'

lsp.record_lsp {
  cmd = { 'ada_language_server' },
  filetypes = { 'ada' },
  root_markers = { 'alire.toml', '.git' },
  deps = {
    {
      cmd = 'ada_language_server',
      depends_on = 'gprbuild',
      install_command = 'alr -n install ada_language_server',
      push_to_path = '.alire/bin',
    },
  },
}
