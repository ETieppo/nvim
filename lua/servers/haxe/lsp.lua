local lsp = require 'core.lsp.registry'

local SERVER_SCRIPT =
  vim.fs.joinpath(vim.fn.stdpath 'data', 'haxe_language_server', 'server.js')

lsp.record_lsp {
  cmd = { 'bun', SERVER_SCRIPT },
  filetypes = { 'haxe' },
  root_markers = { 'build.hxml', 'haxelib.json', '.git' },
  init_options = {
    displayArguments = { 'build.hxml' },
  },
  deps = {
    {
      cmd = 'haxe-language-server',
      check_cmd = ("test -f '%s'"):format(SERVER_SCRIPT),
      depends_on = 'bun',
      git = {
        repo = 'vshaxe/haxe-language-server',
        build_command = table.concat({
          'bun install',
          'bunx --bun lix run vshaxe-build -t language-server',
          ("mkdir -p '%s'"):format(vim.fs.dirname(SERVER_SCRIPT)),
          ("cp bin/server.js '%s'"):format(SERVER_SCRIPT),
        }, ' && '),
      },
    },
  },
}
