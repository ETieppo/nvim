---@type LangToolchainProps
return {
  docs_ignore = true,
  deps = {
    {
      cmd = 'gfortran',
      os = {
        macos = 'gcc',
        linux = 'gcc-fortran',
      },
    },
  },
}
