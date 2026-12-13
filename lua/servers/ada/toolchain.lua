---@type LangToolchainProps
return {
  docs_ignore = true,
  deps = {
    {
      cmd = 'alr',
      os = { linux = 'alire' },
      release = {
        repo = 'alire-project/alire',
        asset_pattern = 'alr-[^"]+-bin-universal-macos\\.zip',
      },
    },
    {
      cmd = 'gnat',
      install_command = 'alr -n install gnat_native',
      push_to_path = '.alire/bin',
    },
    {
      cmd = 'gprbuild',
      install_command = 'alr -n install gprbuild',
      push_to_path = '.alire/bin',
    },
  },
}
