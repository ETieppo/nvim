---@type LangToolchainProps
return {
  short = { 'cob', 'cbl' },
  doc = 'gnu_cobol',
  treesitter_ignore = true,
  deps = {
    {
      cmd = 'cobc',
      install_command = 'gnucobol',
    },
  },
}
