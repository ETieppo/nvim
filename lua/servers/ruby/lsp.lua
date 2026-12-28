local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.ruby.toolchain'

lsp.record_lsp {
  deps = {
    { install_command = 'gem install ruby-lsp && rbenv rehash' },
  },
  cmd = { 'ruby-lsp' },
  filetypes = toolchain.filetypes,
  root_markers = { 'sorbet/config', 'Gemfile', '.git' },
}
