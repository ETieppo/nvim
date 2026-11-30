local fmt = require 'core.formatter.registry'
local toolchain = require 'servers.json.toolchain'

fmt.record_fmt {
  lang = toolchain.filetypes,
  formatter = 'oxfmt',
}
