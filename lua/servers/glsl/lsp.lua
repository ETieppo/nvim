local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.glsl.toolchain'

lsp.record_lsp {
  deps = {
    {
      depends_on = {
        toolchain = 'zig',
        version = '^0.14',
      },
      git = {
        repo = 'nolanderc/glsl_analyzer',
        build_command = 'zig build install -Doptimize=ReleaseSafe --prefix '
          .. '"$HOME/.local"',
      },
    },
  },
  cmd = { 'glsl_analyzer' },
  filetypes = toolchain.filetypes,
  root_markers = { '.git' },
}
