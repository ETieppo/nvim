local fmt = require 'core.formatter.registry'

fmt.record_fmt {
  formatter = 'qmlfmt',
  deps = {
    {
      depends_on = 'blood',
      install_command = 'curl -fsSL '
        .. 'https://raw.githubusercontent.com/etieppo/qmlfmt/master/install.sh '
        .. '| sh',
    },
  },
  config = {
    command = 'qmlfmt',
    args = { '--indent', '2', '-' },
    stdin = true,
  },
}
