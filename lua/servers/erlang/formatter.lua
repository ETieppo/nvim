local fmt = require 'core.formatter.registry'

fmt.record_fmt {
  formatter = 'erlfmt',
  deps = {
    {
      depends_on = 'rebar3',
      os = { macos = 'erlfmt' },
      git = {
        repo = 'WhatsApp/erlfmt',
        build_command = 'rebar3 as release escriptize',
        bin_subdir = '_build/release/bin',
      },
    },
  },
}
