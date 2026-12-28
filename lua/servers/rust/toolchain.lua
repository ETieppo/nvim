---@type LangToolchainProps
return {
  short = 'rs',
  lsp = 'rust-analyzer',
  deps = {
    {
      cmd = 'rustup',
      os = {
        unix = "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | "
          .. 'sh -s -- -y --no-modify-path --component rust-analyzer',
      },
    },
    {
      cmd = 'cargo',
      push_to_path = '.cargo/bin',
      install_command = 'rustup toolchain install stable',
    },
  },
}
