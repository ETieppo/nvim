---@type LangToolchainProps
return {
  filetypes = { 'dockerfile', 'docker' },
  treesitter = 'dockerfile',
  deps = {
    { cmd = 'docker' },
  },
}
