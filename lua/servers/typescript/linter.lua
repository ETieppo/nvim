require('core.linter.registry').record_linter {
  lang = require('servers.typescript.toolchain').SCRIPT_FILETYPES,
  linter = 'oxlint',
}
