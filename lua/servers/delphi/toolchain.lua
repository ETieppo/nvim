---@type LangToolchainProps
return {
  docs_ignore = true,
  filetypes = { 'pascal' },
  treesitter = 'pascal',
  deps = {
    { cmd = 'fpc' },
  },
  filetype_rules = {
    extension = {
      dpk = 'pascal',
    },
  },
}
