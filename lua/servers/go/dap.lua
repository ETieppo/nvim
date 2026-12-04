---@module 'dap'

local dap = require 'core.dap.registry'
local os_mod = require 'deps.sys'

---@return string[]
local function find_main_package_dirs()
  local go = os_mod.which 'go'
  if not go then return {} end

  local output = os_mod.read_program_stdout {
    go,
    'list',
    '-e',
    '-f',
    '{{if eq .Name "main"}}{{.Dir}}{{end}}',
    './...',
  }
  if not output then return {} end

  return vim.split(output, '\n', { trimempty = true })
end

---@return string|table|nil
local function select_main_package()
  local main_package_dirs = find_main_package_dirs()
  if #main_package_dirs == 0 then return nil end

  local selected_dir = require('dap.ui').pick_if_many(
    main_package_dirs,
    'Main package: ',
    ---@param dir string
    ---@return string
    function(dir) return vim.fn.fnamemodify(dir, ':~:.') end
  )
  return selected_dir or require('dap').ABORT
end

dap.record_dap {
  adapter = {
    name = 'delve',
    cmd = 'dlv',
    deps = { { install_command = 'delve' } },
    ---@param path string
    ---@return dap.Adapter
    build = function(path)
      return {
        type = 'server',
        port = '${port}',
        executable = {
          command = path,
          args = { 'dap', '-l', '127.0.0.1:${port}' },
        },
      }
    end,
  },
  configurations = {
    {
      name = 'Debug package',
      program = dap.create_program_with_prompt_fallback(select_main_package),
    },
    { name = 'Debug test', mode = 'test', program = '${fileDirname}' },
  },
}
