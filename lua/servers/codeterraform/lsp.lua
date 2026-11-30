local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.codeterraform.toolchain'

lsp.record_lsp {
  cmd = { 'bun', toolchain.SERVER_DIRECTORY .. '/server.cjs', '--stdio' },
  filetypes = toolchain.filetypes,
  root_markers = { toolchain.ROOT_MARKER },
  workspace_required = true,
}
