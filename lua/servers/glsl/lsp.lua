local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.glsl.toolchain'

lsp.record_lsp {
  deps = { { install_command = 'glsl_analyzer-bin' } },
  cmd = { 'glsl_analyzer' },
  filetypes = toolchain.filetypes,
  root_markers = { '.git' },
}
