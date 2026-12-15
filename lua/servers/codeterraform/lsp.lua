local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.codeterraform.toolchain'

local SERVER_SCRIPT = toolchain.SERVER_DIRECTORY .. '/server.cjs'

lsp.record_lsp {
  cmd = { 'bun', SERVER_SCRIPT, '--stdio' },
  filetypes = toolchain.filetypes,
  root_markers = { toolchain.ROOT_MARKER },
  workspace_required = true,
  deps = {
    {
      cmd = 'codeterraform',
      depends_on = 'bun',
      check_cmd = ("test -f '%s'"):format(SERVER_SCRIPT),
    },
  },
}
