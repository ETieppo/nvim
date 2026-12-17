local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

lsp.record_lsp {
  cmd = { 'clojure-lsp' },
  filetypes = { lang_name },
  root_markers = {
    'project.clj',
    'deps.edn',
    'build.boot',
    'shadow-cljs.edn',
    'bb.edn',
    '.git',
  },
  deps = {
    {
      os = {
        unix = 'curl -fsSL https://raw.githubusercontent.com/clojure-lsp/clojure-lsp/master/install | bash -s -- --dir "$HOME/.local/bin"',
      },
      push_to_path = '.local/bin',
    },
  },
}
