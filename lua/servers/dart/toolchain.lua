---@type LangToolchainProps
return {
  filetypes = { 'dart' },
  deps = {
    { cmd = 'fvm' },
    {
      cmd = 'dart',
      push_env = {
        '$FVM_CACHE_PATH/default/bin',
        '$PUB_CACHE/bin',
      },
      push_to_path = 'export PUB_CACHE="$HOME/.pub-cache"',
      install_command = 'fvm install stable && fvm global stable',
    },
  },
}
