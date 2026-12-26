local fmt = require 'core.formatter.registry'

-- TODO: replace by official at release
fmt.record_fmt {
  formatter = 'bloodfmt',
  deps = {
    {
      install_command = 'curl -fsSL https://raw.githubusercontent.com/devalade/bloodfmt/main/install.sh | sh',
    },
  },
  config = {
    command = 'bloodfmt',
    args = {},
    stdin = true,
  },
}
