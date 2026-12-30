---@type LangToolchainProps
return {
  doc = 'gnu_fortran',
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
