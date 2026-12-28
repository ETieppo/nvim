local lsp = require 'core.lsp.registry'
local os_mod = require 'deps.sys'
local toolchain = require 'servers.zig.toolchain'

lsp.record_lsp {
  deps = {
    { install_command = 'zvm install lts --zls' },
  },
  cmd = { 'zls' },
  filetypes = toolchain.filetypes,
  root_markers = { 'build.zig', '.git' },
  settings = {
    zls = {
      zig_exe_path = os_mod.which 'zig',
      enable_build_on_save = true,
      warn_style = true,
    },
  },
}
