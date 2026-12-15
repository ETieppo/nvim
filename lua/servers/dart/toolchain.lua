---@type LangToolchainProps
return {
  filetypes = { 'dart' },
  deps = {
    { cmd = 'fvm' },
    {
      cmd = 'dart',
      push_env = {
        'export PUB_CACHE="$HOME/.pub-cache"',
        'export PATH="$PATH:$PUB_CACHE/bin"',
      },
      push_to_path = 'fvm/default/bin',
      install_command = 'fvm install stable && fvm global stable',
    },
  },
}
