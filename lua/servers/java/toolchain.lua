---@type LangToolchainProps
return {
  doc = { 'openjdk' },
  deps = {
    {
      cmd = 'java',
      min_version = '21',
      os = {
        linux = 'jdk{major}-openjdk',
        macos = 'openjdk{@major}',
        windows = 'java/openjdk{major}',
      },
      push_to_path = { macos = '/opt/homebrew/opt/openjdk{@major}/bin' },
    },
  },
}
