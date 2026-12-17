local lsp = require 'core.lsp.registry'
local os_mod = require 'deps.sys'
local OsNameEnum = require('deps.enums').OsNameEnum
local lang_name = require('utils.helpers').get_this_directory_name()

local release_os_name = os_mod.get_name() == OsNameEnum.macos and 'osx'
  or 'linux'

lsp.record_lsp {
  cmd = { 'serve-d' },
  filetypes = { lang_name },
  root_markers = { 'dub.json', 'dub.sdl', '.git' },
  deps = {
    {
      release = {
        repo = 'Pure-D/serve-d',
        asset_pattern = ('%s-%s\\.tar\\.gz'):format(
          release_os_name,
          vim.uv.os_uname().machine
        ),
        bin_subdir = '.',
      },
    },
  },
}
