local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.sql.toolchain'

lsp.record_lsp {
  cmd = { 'sqls' },
  filetypes = toolchain.filetypes,
  root_markers = { 'config.yml', '.git' },
  deps = {
    {
      depends_on = 'go',
      install_command = 'go install github.com/sqls-server/sqls@latest',
      push_to_path = '.go/bin',
    },
  },
}
