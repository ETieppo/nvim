---@type LangToolchainProps
return {
  docs_ignore = true,
  deps = {
    {
      cmd = 'gleam',
      depends_on = 'rebar3',
    },
  },
}
