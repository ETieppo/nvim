local fmt = require 'core.formatter.registry'

fmt.record_fmt {
  formatter = 'perltidy',
  deps = {
    {
      os = { linux = 'perl-tidy' },
    },
  },
}
