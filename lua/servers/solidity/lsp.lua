local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

lsp.record_lsp {
  cmd = { 'nomicfoundation-solidity-language-server', '--stdio' },
  filetypes = { lang_name },
  root_markers = {
    'hardhat.config.js',
    'hardhat.config.ts',
    'foundry.toml',
    'remappings.txt',
    'truffle-config.js',
    'package.json',
    '.git',
  },
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun add -g @nomicfoundation/solidity-language-server',
    },
  },
}
