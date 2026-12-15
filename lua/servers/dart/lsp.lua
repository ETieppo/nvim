local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.dart.toolchain'

lsp.record_lsp {
  cmd = { 'dart', 'language-server', '--protocol=lsp' },
  filetypes = toolchain.filetypes,
  root_markers = { 'pubspec.yaml', '.git' },
  init_options = { usePlaceholders = true },
}
