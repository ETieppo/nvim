---@module 'dap'

local dap = require 'core.dap.registry'

dap.record_dap {
  adapter = {
    name = 'flutter',
    cmd = 'flutter',
    ---@param path string
    ---@return dap.Adapter
    build = function(path)
      return {
        type = 'executable',
        command = path,
        args = { 'debug-adapter' },
        options = { initialize_timeout_sec = 30 },
      }
    end,
  },
  configurations = {
    {
      name = 'Launch Flutter app',
      program = '${workspaceFolder}/lib/main.dart',
    },
    {
      name = 'Attach to Flutter app',
      request = 'attach',
    },
  },
}
