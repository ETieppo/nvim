local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.ocaml.toolchain'

lsp.record_lsp {
  cmd = { 'ocamllsp' },
  filetypes = toolchain.filetypes,
  root_markers = { 'dune-project', 'dune-workspace', 'esy.json', '.git' },
  deps = {
    {
      cmd = 'ocamllsp',
      depends_on = 'ocaml',
      install_command = ('opam install --switch %s ocaml-lsp-server -y'):format(
        toolchain.DEFAULT_SWITCH
      ),
      push_to_path = '.opam/' .. toolchain.DEFAULT_SWITCH .. '/bin',
    },
  },
}
