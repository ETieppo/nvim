---@type LangToolchainProps
return {
  deps = {
    {
      cmd = 'nix',
      os = {
        unix = 'curl -sSfL '
          .. 'https://channels.nixos.org/nix-latest/nix-installer | sh -s '
          .. '-- install --enable-flakes --no-confirm',
      },
      push_to_path = '/nix/var/nix/profiles/default/bin',
    },
  },
}
