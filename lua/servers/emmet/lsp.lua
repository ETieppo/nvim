local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.emmet.toolchain'

lsp.record_lsp {
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun i -g @olrtg/emmet-language-server',
    },
  },
  cmd = { 'emmet-language-server', '--stdio' },
  filetypes = toolchain.filetypes,
  root_markers = { '.git' },
  init_options = {
    showAbbreviationSuggestions = true,
    showExpandedAbbreviation = 'always',
    showSuggestionsAsSnippets = false,
  },
}
