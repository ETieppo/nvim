---@type LangToolchainProps
return {
  short = 'sol',
  docs_ignore = true,
  deps = {
    {
      cmd = 'solc',
      install_command = 'solidity',
    },
  },
}
