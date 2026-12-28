local dap = require 'core.dap.registry'
local toolchain = require 'servers.delphi.toolchain'

dap.record_dap {
  adapter = 'lldb',
  filetypes = toolchain.filetypes,
}
