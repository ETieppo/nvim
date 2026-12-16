local SCRIPT_FILETYPES = {
  'javascript',
  'javascriptreact',
  'typescript',
  'typescriptreact',
}
local ANGULAR_TEMPLATE_FILETYPE = 'htmlangular'
local ANGULAR_ROOT_MARKERS = { 'angular.json', 'nx.json' }
local HTML_FILETYPES = { 'html', ANGULAR_TEMPLATE_FILETYPE }
local MARKUP_FILETYPES = vim.list_extend(vim.list_slice(HTML_FILETYPES), {
  'css',
  'scss',
  'sass',
  'less',
  'vue',
  'svelte',
  'astro',
})

---@type LangToolchainProps
return {
  short = 'ts',
  filetypes = vim.list_extend(
    vim.list_slice(SCRIPT_FILETYPES),
    MARKUP_FILETYPES
  ),
  deps = {
    {
      cmd = 'bun',
      os = {
        unix = 'curl -fsSL https://bun.sh/install | bash',
        windows = 'powershell -c "irm bun.sh/install.ps1|iex"',
      },
    },
  },
  treesitter = { 'typescript', 'tsx', 'javascript', 'html', 'angular' },
  doc = { 'typescript', 'html', 'react', 'bun', 'angular' },
  filetype_rules = {
    pattern = { ['.*%.component%.html'] = ANGULAR_TEMPLATE_FILETYPE },
  },
  SCRIPT_FILETYPES = SCRIPT_FILETYPES,
  HTML_FILETYPES = HTML_FILETYPES,
  MARKUP_FILETYPES = MARKUP_FILETYPES,
  ANGULAR_TEMPLATE_FILETYPE = ANGULAR_TEMPLATE_FILETYPE,
  ANGULAR_ROOT_MARKERS = ANGULAR_ROOT_MARKERS,
}
