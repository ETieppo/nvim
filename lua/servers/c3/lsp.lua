local lsp = require 'core.lsp.registry'

lsp.record_lsp {
  cmd = { 'c3ls' },
  filetypes = { 'c3', 'c3i' },
  deps = {
    {
      cmd = 'c3ls',
      depends_on = 'c3c',
      git = {
        repo = 'c3lang/c3ls',
        build_command = 'c3c build -O2 && install -m 755 build/c3ls "$HOME/.local/bin/c3ls"',
      },
      push_to_path = '.local/bin',
    },
  },
}
