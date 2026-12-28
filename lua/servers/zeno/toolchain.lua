---@type LangToolchainProps
return {
  docs_ignore = true,
  treesitter_ignore = true,
  deps = {
    {
      cmd = 'zeno',
      os = {
        unix = 'curl -fsSL '
          .. 'https://github.com/zeno-src/zeno-lang/releases/latest/download/install.sh '
          .. '| sh',
      },
    },
  },
  filetype_rules = {
    extension = {
      zeno = 'zeno',
    },
  },
}
