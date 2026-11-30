local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.docker.toolchain'

lsp.record_lsp {
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun add -g dockerfile-language-server-nodejs',
    },
  },
  cmd = { 'docker-langserver', '--stdio' },
  filetypes = toolchain.filetypes,
}
