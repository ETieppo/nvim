local lint = require 'core.linter.registry'

lint.record_linter {
  linter = 'credo',
  config = { cmd = 'mix' },
}
