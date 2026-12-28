local toolchain = require 'servers.typescript.toolchain'

require('core.formatter.registry').record_fmt {
  lang = vim.list_extend(
    vim.list_slice(toolchain.HTML_FILETYPES),
    toolchain.SCRIPT_FILETYPES
  ),
  formatter = 'oxfmt',
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun i -g oxfmt',
    },
  },
}
