local fmt = require 'core.formatter.registry'
local toolchain = require 'servers.css.toolchain'

fmt.record_fmt {
  lang = toolchain.filetypes,
  formatter = 'prettierd',
}
