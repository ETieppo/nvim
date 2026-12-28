local fmt = require 'core.formatter.registry'

-- TODO: replace by official at release
fmt.record_fmt {
  formatter = 'blood_fmt',
  deps = {
    {
      archive = {
        url = 'https://github.com/anis-dr/blood/archive/refs/heads/feat/blood-fmt.tar.gz',
        build_command = 'cd blood-feat-blood-fmt && blood build '
          .. 'blood.drive.main -o "$HOME/.local/bin/blood_fmt"',
      },
    },
  },
  config = {
    command = 'blood_fmt',
    args = {
      'fmt',
      '--stdin-filepath',
      '$FILENAME',
      '-',
    },
    stdin = true,
  },
}
