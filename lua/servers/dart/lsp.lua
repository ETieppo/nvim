local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.dart.toolchain'

lsp.record_lsp {
  cmd = { 'dart', '--lsp' },
  filetypes = toolchain.filetypes,
  root_markers = { 'go.work', 'go.mod', '.git', '.hg' },
  init_options = { usePlaceholders = true },
}
