local fmt = require 'core.formatter.registry'

fmt.record_fmt {
  formatter = 'zeno_format',
  config = {
    command = 'zeno',
    args = {
      'format',
      '$FILENAME',
    },
    stdin = false,
  },
}
