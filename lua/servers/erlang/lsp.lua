local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

lsp.record_lsp {
  cmd = { 'elp', 'server' },
  filetypes = { lang_name },
  root_markers = { 'rebar.config', 'erlang.mk', '.git' },
  deps = {
    {
      os = { macos = 'erlang-language-platform' },
      release = {
        repo = 'WhatsApp/erlang-language-platform',
        asset_pattern = ('elp-linux-%s-[^"]+\\.tar\\.gz'):format(
          vim.uv.os_uname().machine
        ),
        bin_subdir = '.',
      },
    },
  },
}
