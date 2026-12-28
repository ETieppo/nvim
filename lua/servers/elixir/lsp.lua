local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.elixir.toolchain'

lsp.record_lsp {
  cmd = { 'expert', '--stdio' },
  filetypes = toolchain.filetypes,
  root_markers = { 'mix.exs', '.git' },
  init_options = { usePlaceholders = true },
}
