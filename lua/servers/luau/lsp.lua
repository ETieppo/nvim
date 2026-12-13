local lsp = require 'core.lsp.registry'

lsp.record_lsp {
  cmd = { 'luau-lsp', 'lsp' },
  filetypes = { 'luau' },
  root_markers = { '.luaurc', 'rokit.toml', '.git' },
  deps = {
    {
      cmd = 'luau-lsp',
      depends_on = 'rokit',
      install_command = 'rokit add --global JohnnyMorganz/luau-lsp',
    },
  },
}
