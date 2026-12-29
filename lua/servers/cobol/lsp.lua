local lsp = require 'core.lsp.registry'
local ocaml_toolchain = require 'servers.ocaml.toolchain'

local SERVER_COMMAND = 'superbol-free'
local OPAM_SWITCH = 'superbol-studio'
local OCAML_VERSION = '4.14.2'
local BUILT_BINARY_DIR = '_build/install/default/bin'
local STORAGE_DIR = vim.fs.joinpath(vim.fn.stdpath 'cache', 'superbol')

lsp.record_lsp {
  cmd = {
    SERVER_COMMAND,
    'lsp',
    '--force-syntax-diagnostics',
    '--storage-directory=' .. STORAGE_DIR,
  },
  filetypes = { 'cobol' },
  root_markers = { 'superbol.toml', '.git' },
  on_attach = function(_, buffer) vim.bo[buffer].syntax = 'OFF' end,
  deps = {
    {
      depends_on = 'opam',
      git = {
        repo = 'OCamlPro/superbol-studio-oss',
        build_command = table.concat({
          ocaml_toolchain.OPAM_SWITCH_CREATE(OPAM_SWITCH, OCAML_VERSION),
          ('opam install --switch %s ./opam/*.opam --deps-only -y'):format(
            OPAM_SWITCH
          ),
          ('opam exec --switch %s -- dune build %s/%s'):format(
            OPAM_SWITCH,
            BUILT_BINARY_DIR,
            SERVER_COMMAND
          ),
        }, ' && '),
        bin_subdir = BUILT_BINARY_DIR,
      },
    },
  },
}
