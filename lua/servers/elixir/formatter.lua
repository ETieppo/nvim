local fmt = require 'core.formatter.registry'
local toolchain = require 'servers.elixir.toolchain'

fmt.record_fmt {
  lang = toolchain.filetypes,
  formatter = 'mix',
}
