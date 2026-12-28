---@type LangToolchainProps
return {
  filetypes = { 'haskell', 'lhaskell' },
  deps = {
    {
      cmd = 'ghcup',
      os = {
        unix = 'curl --proto =https --tlsv1.2 -sSf '
          .. 'https://get-ghcup.haskell.org | '
          .. 'BOOTSTRAP_HASKELL_NONINTERACTIVE=1 '
          .. 'BOOTSTRAP_HASKELL_MINIMAL=1 sh',
      },
      push_to_path = '.ghcup/bin',
    },
    {
      cmd = 'ghc',
      install_command = 'ghcup install ghc --set recommended',
    },
    {
      cmd = 'cabal',
      install_command = 'ghcup install cabal --set recommended',
    },
  },
}
