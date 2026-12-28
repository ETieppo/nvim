local fmt = require 'core.formatter.registry'
local toolchain = require 'servers.tofu.toolchain'

fmt.record_fmt {
  lang = toolchain.TERRAFORM,
  formatter = 'tofu_fmt',
  deps = {
    { cmd = 'tofu' },
  },
}
