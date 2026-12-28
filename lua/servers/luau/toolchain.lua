---@type LangToolchainProps
return {
  docs_ignore = true,
  deps = {
    { cmd = 'luau' },
    {
      cmd = 'rokit',
      os = {
        unix = 'curl -sSf '
          .. 'https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh '
          .. '| bash',
      },
      push_to_path = '.rokit/bin',
    },
  },
}
