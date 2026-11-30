local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.json.toolchain'

lsp.record_lsp {
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun add -g vscode-langservers-extracted',
    },
  },
  cmd = { 'vscode-json-language-server', '--stdio' },
  filetypes = toolchain.filetypes,
  root_markers = { '.git' },
}
