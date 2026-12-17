local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.delphi.toolchain'

local PROJECT_EXTENSIONS = { 'dproj', 'dpr', 'dpk', 'lpi', 'lpr' }

---@param file_name string
---@return boolean
local function is_project_file(file_name)
  return vim.list_contains(PROJECT_EXTENSIONS, vim.fs.ext(file_name))
end

lsp.record_lsp {
  cmd = { 'delphi-lsp' },
  filetypes = toolchain.filetypes,
  root_dir = function(buffer, on_dir)
    on_dir(vim.fs.root(buffer, { '.git', is_project_file }))
  end,
  deps = {
    {
      depends_on = 'go',
      push_to_path = '.local/bin',
      git = {
        repo = 'IvoRNF/delphi-lsp',
        build_command = 'go build -o "$HOME/.local/bin/delphi-lsp" ./cmd/delphi-lsp',
      },
    },
  },
}
