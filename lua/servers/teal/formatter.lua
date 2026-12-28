local fmt = require 'core.formatter.registry'
local toolchain = require 'servers.teal.toolchain'

fmt.record_fmt {
  formatter = 'cerulean',
  deps = {
    { os = toolchain.LUAROCKS_INSTALL 'cerulean' },
  },
  config = {
    command = 'ceru',
    stdin = false,
    args = {},
  },
}
