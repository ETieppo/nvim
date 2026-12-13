local dap = require 'core.dap.registry'
local dap_helpers = require 'core.dap.helpers'
local os_mod = require 'deps.sys'

local LINKED_EXECUTABLE_PATTERN = "linked to executable '(.-)'"

---@return string|table|nil
local function build_c3_project_executable()
  local c3c = os_mod.which 'c3c'
  local root = vim.fn.getcwd()
  if not c3c or vim.fn.filereadable(root .. '/project.json') == 0 then
    return nil
  end

  local build = dap_helpers.run_debug_build { c3c, 'build', '-O0' }
  if build == require('dap').ABORT then return build end

  local executables = {}
  for path in (build.stdout or ''):gmatch(LINKED_EXECUTABLE_PATTERN) do
    table.insert(executables, vim.fs.joinpath(root, path))
  end
  return dap_helpers.select_path(executables, 'Executable: ')
end

dap.record_dap {
  adapter = 'lldb',
  configurations = {
    {
      name = 'Debug (c3c project)',
      program = dap_helpers.create_program_with_prompt_fallback(
        build_c3_project_executable
      ),
    },
  },
}
