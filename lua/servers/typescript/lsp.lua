local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.typescript.toolchain'

local ANGULAR_SERVER = 'ngserver'

lsp.record_lsp {
  deps = { { install_command = 'bun i -g typescript' } },
  cmd = { 'tsc', '--lsp', '--stdio' },
  filetypes = toolchain.SCRIPT_FILETYPES,
  root_markers = {
    'jsconfig.json',
    'tsconfig.json',
    'package.json',
    '.git',
  },
  init_options = {
    hostInfo = 'neovim',
  },
}

lsp.record_lsp {
  name = 'oxlint',
  deps = { { depends_on = 'bun', install_command = 'bun i -g oxlint' } },
  cmd = { 'oxlint', '--lsp' },
  filetypes = toolchain.SCRIPT_FILETYPES,
  root_markers = {
    '.oxlintrc.json',
    '.oxlintrc.jsonc',
    'oxlint.config.ts',
    'package.json',
    '.git',
  },
}

lsp.record_lsp {
  name = 'emmet',
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun i -g @olrtg/emmet-language-server',
    },
  },
  cmd = { 'emmet-language-server', '--stdio' },
  filetypes = vim.list_extend(
    { 'javascriptreact', 'typescriptreact' },
    toolchain.MARKUP_FILETYPES
  ),
  root_markers = { '.git' },
  init_options = {
    showAbbreviationSuggestions = true,
    showExpandedAbbreviation = 'always',
    showSuggestionsAsSnippets = false,
  },
}

lsp.record_lsp {
  name = 'angular',
  deps = {
    {
      cmd = ANGULAR_SERVER,
      depends_on = 'bun',
      install_command = 'bun i -g @angular/language-server',
    },
  },
  cmd = function(dispatchers, config)
    local executable = vim.fn.exepath(ANGULAR_SERVER)
    local probe_location =
      vim.fs.dirname(vim.uv.fs_realpath(executable) or executable)
    return vim.lsp.rpc.start({
      ANGULAR_SERVER,
      '--stdio',
      '--tsProbeLocations',
      probe_location,
      '--ngProbeLocations',
      probe_location,
    }, dispatchers, {
      cwd = config.cmd_cwd or config.root_dir,
      detached = config.detached,
    })
  end,
  filetypes = { 'typescript', 'html', toolchain.ANGULAR_TEMPLATE_FILETYPE },
  root_markers = { 'angular.json', 'nx.json' },
  workspace_required = true,
  on_attach = function(client, buffer)
    vim.keymap.set(
      'n',
      'grn',
      function() vim.lsp.buf.rename(nil, { name = client.name }) end,
      { buffer = buffer, desc = 'LSP: Re[n]ame' }
    )
  end,
}
