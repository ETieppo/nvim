---@type LangToolchainProps
return {
  depends_on = 'java',
  doc = { 'scala~3' },
  filetypes = { 'scala', 'sbt' },
  deps = {
    { cmd = 'scala' },
    { cmd = 'sbt' },
  },
}
