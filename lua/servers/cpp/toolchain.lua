---@type LangToolchainProps
return {
  short = 'c',
  filetypes = { 'cpp', 'c' },
  treesitter = { 'cpp', 'c' },
  deps = {
    { cmd = 'cmake' },
  },
}
