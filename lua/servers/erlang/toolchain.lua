---@type LangToolchainProps
return {
  short = 'erl',
  deps = {
    {
      cmd = 'erl',
      install_command = 'erlang',
    },
    { cmd = 'rebar3' },
  },
}
