local fmt = require 'core.formatter.registry'
local toolchain = require 'servers.delphi.toolchain'

fmt.record_fmt {
  lang = toolchain.filetypes,
  formatter = 'pasfmt',
  deps = {
    {
      depends_on = 'cargo',
      install_command = 'cargo install --git '
        .. 'https://github.com/integrated-application-development/pasfmt '
        .. 'pasfmt --locked',
      push_to_path = '.cargo/bin',
    },
  },
}
