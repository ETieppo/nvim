local fmt = require 'core.formatter.registry'

local OXFMT_CONFIG_PATH = vim.fs.joinpath(
  vim.fn.stdpath 'config',
  'lua',
  'servers',
  'markdown',
  'oxfmtrc.json'
)

fmt.record_fmt {
  formatter = 'oxfmt_markdown',
  config = {
    command = 'oxfmt',
    stdin = true,
    args = {
      '--config',
      OXFMT_CONFIG_PATH,
      '--stdin-filepath',
      '$FILENAME',
    },
  },
}
