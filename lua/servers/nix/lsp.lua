local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

lsp.record_lsp {
  cmd = { 'nixd' },
  filetypes = { lang_name },
  root_markers = { 'flake.nix', '.git' },
  deps = {
    {
      install_command = "nix profile add 'nixpkgs#nixd'",
      push_to_path = '.nix-profile/bin',
    },
  },
}
