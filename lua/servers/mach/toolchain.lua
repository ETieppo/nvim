---@type LangToolchainProps
return {
  docs_ignore = true,
  deps = {
    {
      cmd = 'mach',
      os = {
        unix = 'curl -fsSL https://machlang.org/install.sh | '
          .. 'MACH_INSTALL_DIR="$HOME/.local/bin" sh',
        windows = '$env:MACH_INSTALL_DIR = "$HOME/.local/bin"; irm '
          .. 'https://machlang.org/install.ps1 | iex',
      },
      push_to_path = { windows = '.local/bin' },
    },
  },
  treesitter_install = {
    url = 'https://github.com/briar-systems/mach-tree-sitter',
    queries = 'queries',
  },
  filetype_rules = {
    extension = {
      mach = 'mach',
    },
  },
}
