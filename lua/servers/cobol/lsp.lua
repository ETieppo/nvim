local lsp = require 'core.lsp.registry'
local ocaml_toolchain = require 'servers.ocaml.toolchain'

local OPAM_SWITCH = 'superbol-studio'
local OCAML_VERSION = '4.14.2'

lsp.record_lsp {
  cmd = { 'superbol-free', 'lsp' },
  filetypes = { 'cobol' },
  root_markers = { 'superbol.toml', '.git' },
  deps = {
    {
      cmd = 'superbol-free',
      depends_on = 'opam',
      git = {
        repo = 'OCamlPro/superbol-studio-oss',
        build_command = table.concat({
          ocaml_toolchain.OPAM_SWITCH_CREATE(OPAM_SWITCH, OCAML_VERSION),
          ('opam install --switch %s drom -y'):format(OPAM_SWITCH),
          ('opam exec --switch %s -- drom install --switch %s -y'):format(
            OPAM_SWITCH,
            OPAM_SWITCH
          ),
        }, ' && '),
      },
      push_to_path = '.opam/' .. OPAM_SWITCH .. '/bin',
    },
  },
}
