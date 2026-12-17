local fmt = require 'core.formatter.registry'

fmt.record_fmt {
  formatter = 'erlfmt',
  deps = {
    {
      depends_on = 'rebar3',
      os = { macos = 'erlfmt' },
      push_to_path = { linux = '.local/bin' },
      git = {
        repo = 'WhatsApp/erlfmt',
        build_command = table.concat({
          'rebar3 as release escriptize',
          'mkdir -p "$HOME/.local/bin"',
          'install -m 755 _build/release/bin/erlfmt "$HOME/.local/bin/erlfmt"',
        }, ' && '),
      },
    },
  },
}
