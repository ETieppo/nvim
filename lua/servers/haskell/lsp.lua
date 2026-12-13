local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.haskell.toolchain'

lsp.record_lsp {
  cmd = { 'haskell-language-server-wrapper', '--lsp' },
  filetypes = toolchain.filetypes,
  root_markers = {
    'hie.yaml',
    'stack.yaml',
    'cabal.project',
    'package.yaml',
    '.git',
  },
  deps = {
    {
      cmd = 'haskell-language-server-wrapper',
      depends_on = 'ghc',
      install_command = 'ghcup install hls --set recommended',
    },
  },
}
