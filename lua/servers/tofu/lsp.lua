local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.tofu.toolchain'

lsp.record_lsp {
  cmd = {
    'tofu-ls',
    'serve',
  },
  filetypes = toolchain.filetypes,
  root_markers = {
    '.terraform',
    '.git',
  },
}
