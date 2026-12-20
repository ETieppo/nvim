local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

lsp.record_lsp {
  cmd = { 'kotlin-lsp', '--stdio' },
  filetypes = { lang_name },
  deps = {
    {
      cmd = 'kotlin-lsp',
      os = { macos = 'brew install --cask kotlin-lsp' },
    },
  },
  root_markers = {
    'settings.gradle',
    'settings.gradle.kts',
    'build.gradle',
    'build.gradle.kts',
    'pom.xml',
    '.git',
  },
}
