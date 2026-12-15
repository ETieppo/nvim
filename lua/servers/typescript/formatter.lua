local toolchain = require 'servers.typescript.toolchain'

require('core.formatter.registry').record_fmt {
  lang = vim.list_extend(
    { toolchain.ANGULAR_TEMPLATE_FILETYPE },
    toolchain.SCRIPT_FILETYPES
  ),
  formatter = 'oxfmt',
  deps = { { depends_on = 'bun', install_command = 'bun i -g oxfmt' } },
}
