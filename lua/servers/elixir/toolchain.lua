---@type LangToolchainProps
return {
  short = 'ex',
  filetypes = {
    'elixir',
    'eelixir',
    'heex',
  },
  treesitter = {
    'elixir',
    'heex',
    'eex',
  },
  deps = {
    { cmd = 'elixir' },
  },
}
