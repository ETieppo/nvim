---@type LangToolchainProps
return {
  docs_ignore = true,
  treesitter_ignore = true,
  deps = {
    {
      cmd = 'raku',
      install_command = 'rakudo',
    },
  },
}
