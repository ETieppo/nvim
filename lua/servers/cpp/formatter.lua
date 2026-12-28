local fmt = require 'core.formatter.registry'
local toolchain = require 'servers.cpp.toolchain'

fmt.record_fmt {
  lang = toolchain.filetypes,
  formatter = 'clang-format',
  deps = {
    {
      os = { linux = 'clang' },
    },
  },
}
