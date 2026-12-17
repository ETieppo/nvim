local fmt = require 'core.formatter.registry'

fmt.record_fmt {
  formatter = 'nixfmt',
  deps = {
    {
      install_command = "nix profile add 'nixpkgs#nixfmt'",
      push_to_path = '.nix-profile/bin',
    },
  },
}
