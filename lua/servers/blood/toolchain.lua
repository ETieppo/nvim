---@type LangToolchainProps
return {
  docs_ignore = true,
  plugin_docs = {
    plugin = 'blood',
    directory = 'docs/guide',
  },
  deps = {
    {
      cmd = 'clang',
      supported_os = { 'linux' },
    },
    {
      cmd = 'blood',
      os = {
        unix = 'curl -fsSL '
          .. 'https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh '
          .. '| sh',
      },
      push_to_path = '.blood/bin',
    },
  },
  treesitter_install = {
    url = 'https://github.com/anomalyco/tree-sitter-blood',
    queries = 'queries',
  },
  filetype_rules = {
    extension = {
      blood = 'blood',
    },
  },
}
