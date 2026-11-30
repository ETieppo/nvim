local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.zig.toolchain'

local zig = vim.fn.exepath 'zig'

lsp.record_lsp {
  deps = { { install_command = 'zvm install lts --zls' } },
  cmd = { 'zls' },
  filetypes = toolchain.filetypes,
  root_markers = { 'build.zig', '.git' },
  settings = {
    zls = {
      zig_exe_path = zig ~= '' and zig or nil,
      enable_build_on_save = true,
      warn_style = true,
    },
  },
}
