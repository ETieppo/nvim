local ELAN_BIN = '.elan/bin'

---@type LangToolchainProps
return {
  docs_ignore = true,
  treesitter_ignore = true,
  deps = {
    {
      cmd = 'elan',
      os = {
        unix = 'curl -sSf https://elan.lean-lang.org/elan-init.sh | sh -s '
          .. '-- -y --no-modify-path',
      },
      push_to_path = ELAN_BIN,
    },
    {
      cmd = 'lake',
      install_command = 'elan default stable',
      push_to_path = ELAN_BIN,
    },
  },
}
