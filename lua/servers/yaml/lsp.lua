local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.yaml.toolchain'

lsp.record_lsp {
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun add -g yaml-language-server',
    },
  },
  cmd = { 'yaml-language-server', '--stdio' },
  filetypes = toolchain.filetypes,
  root_markers = {},
}
