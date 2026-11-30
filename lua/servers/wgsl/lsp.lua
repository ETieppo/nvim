local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.wgsl.toolchain'

lsp.record_lsp {
  cmd = { 'wgsl-analyzer' },
  filetypes = toolchain.filetypes,
  root_markers = { 'wesl.toml', '.git' },
  on_init = function(client)
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
}
