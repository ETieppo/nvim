local lsp = require 'core.lsp.registry'

local SERVER_DIRECTORY =
  vim.fs.joinpath(vim.fn.stdpath 'data', 'raku_navigator')
local SERVER_SCRIPT = vim.fs.joinpath(SERVER_DIRECTORY, 'out', 'server.js')

lsp.record_lsp {
  cmd = { 'bun', SERVER_SCRIPT, '--stdio' },
  filetypes = { 'raku' },
  root_markers = { 'META6.json', '.git' },
  deps = {
    {
      cmd = 'raku-navigator',
      check_cmd = ("test -f '%s'"):format(SERVER_SCRIPT),
      depends_on = 'bun',
      git = {
        repo = 'bscan/RakuNavigator',
        build_command = table.concat({
          'cd server',
          'bun install',
          'bunx --package typescript@4 tsc -p .',
          ("rm -rf '%s'"):format(SERVER_DIRECTORY),
          ("mkdir -p '%s'"):format(vim.fs.dirname(SERVER_DIRECTORY)),
          ("cp -R . '%s'"):format(SERVER_DIRECTORY),
        }, ' && '),
      },
    },
  },
}
