---@type LangToolchainProps
return {
  short = 'mbt',
  docs_ignore = true,
  deps = {
    {
      cmd = 'moon',
      os = {
        unix = 'curl -fsSL https://cli.moonbitlang.com/install/unix.sh | '
          .. 'PATH="$HOME/.moon/bin:$PATH" bash',
        windows = 'irm https://cli.moonbitlang.com/install/powershell.ps1 | '
          .. 'iex',
      },
      push_to_path = '.moon/bin',
    },
  },
  treesitter_install = {
    url = 'https://github.com/moonbitlang/tree-sitter-moonbit',
    queries = 'queries',
  },
  filetype_rules = {
    extension = {
      mbt = 'moonbit',
      mbti = 'moonbit',
    },
    filename = {
      ['moon.mod'] = 'moonbit',
      ['moon.pkg'] = 'moonbit',
      ['moon.work'] = 'moonbit',
    },
  },
}
