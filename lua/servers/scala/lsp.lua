local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.scala.toolchain'

lsp.record_lsp {
  cmd = { 'metals' },
  filetypes = toolchain.filetypes,
  root_markers = {
    'build.sbt',
    'build.sc',
    'build.mill',
    'project.scala',
    'build.gradle',
    'pom.xml',
    '.git',
  },
  init_options = { statusBarProvider = 'show-message' },
}
