local lsp = require 'core.lsp.registry'

lsp.record_lsp {
  cmd = { 'c3ls' },
  filetypes = { 'c3', 'c3i' },
  deps = {
    {
      depends_on = 'c3c',
      git = {
        repo = 'c3lang/c3ls',
        build_command = 'c3c build -O2',
        bin_subdir = 'build',
      },
    },
  },
}
