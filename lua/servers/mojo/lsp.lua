local lsp = require 'core.lsp.registry'

local LSP_SERVER = 'mojo-lsp-server'
local ROOT_MARKERS = { 'pixi.toml', 'pyproject.toml', '.git' }
local SDK_LSP_SERVER_PATTERNS = {
  '.pixi/envs/default/bin/' .. LSP_SERVER,
  '.pixi/envs/*/bin/' .. LSP_SERVER,
  '.venv/bin/' .. LSP_SERVER,
}

---@param root string|nil
---@return string
local function find_sdk_lsp_server(root)
  if not root then return LSP_SERVER end

  for _, pattern in ipairs(SDK_LSP_SERVER_PATTERNS) do
    local path = vim.fn.glob(vim.fs.joinpath(root, pattern), true, true)[1]
    if path then return path end
  end
  return LSP_SERVER
end

lsp.record_lsp {
  cmd = function(dispatchers, config)
    return vim.lsp.rpc.start(
      { find_sdk_lsp_server(config.root_dir) },
      dispatchers,
      { cwd = config.cmd_cwd or config.root_dir, detached = config.detached }
    )
  end,
  filetypes = { 'mojo' },
  root_dir = function(buffer, on_dir)
    local root = vim.fs.root(buffer, ROOT_MARKERS)
    if vim.fn.executable(find_sdk_lsp_server(root)) == 1 then on_dir(root) end
  end,
  deps = {},
}
