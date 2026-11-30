require('core.linter.registry').record_linter {
  lang = require('servers.typescript.toolchain').filetypes,
  linter = 'oxlint',
}
