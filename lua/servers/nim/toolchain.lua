---@type LangToolchainProps
return {
  deps = {
    { cmd = 'nim' },
    {
      cmd = 'nimble',
      depends_on = 'nim',
      os = { macos = 'nim' },
    },
  },
}
