---@type LangToolchainProps
return {
  short = { 'cob', 'cbl' },
  docs_ignore = true,
  treesitter_ignore = true,
  deps = {
    {
      cmd = 'cobc',
      install_command = 'gnucobol',
    },
  },
}
