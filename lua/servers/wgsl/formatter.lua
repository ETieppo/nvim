local fmt = require 'core.formatter.registry'
local toolchain = require 'servers.wgsl.toolchain'

fmt.record_fmt {
  lang = toolchain.filetypes,
  formatter = 'wgslfmt',
  deps = {
    {
      depends_on = 'cargo',
      install_command = 'cargo install --git '
        .. 'https://github.com/wgsl-analyzer/wgsl-analyzer wgslfmt '
        .. '--locked',
    },
  },
  config = {
    stdin = true,
    command = 'wgslfmt',
    args = {
      '-',
      '--silent',
      '--config',
      'indent_width=2',
      '--config',
      'max_line_width=80',
    },
  },
}
