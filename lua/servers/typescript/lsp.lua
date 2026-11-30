local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.typescript.toolchain'

lsp.record_lsp {
  deps = { { install_command = 'bun i -g typescript' } },
  cmd = { 'tsc', '--lsp', '--stdio' },
  filetypes = toolchain.filetypes,
  root_markers = {
    'jsconfig.json',
    'tsconfig.json',
    'package.json',
    '.git',
  },
  init_options = {
    hostInfo = 'neovim',
  },
}
