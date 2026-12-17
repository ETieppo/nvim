local dap = require 'core.dap.registry'
local dap_helpers = require 'core.dap.helpers'
local os_mod = require 'deps.sys'
local storage = require 'utils.storage'

---@class MachReportRecordProps
---@field record string
---@field kind? string
---@field out? string
---@field default? boolean

---@return string|table|nil
local function build_mach_project_executable()
  local mach = os_mod.which 'mach'
  local root = vim.fn.getcwd()
  if not mach or vim.fn.filereadable(root .. '/mach.toml') == 0 then
    return nil
  end

  local build = dap_helpers.run_debug_build { mach, 'build', '.' }
  if build == require('dap').ABORT then return build end

  local project = vim
    .system({ mach, 'project', 'info', '.', '--report', 'json' }, { text = true })
    :wait()

  ---@type MachReportRecordProps[]
  local artifacts = {}
  for line in vim.gsplit(project.stderr or '', '\n', { trimempty = true }) do
    local report = storage.decode_json(line) --[[@as MachReportRecordProps|nil]]
    if report and report.record == 'artifact' then
      table.insert(artifacts, report)
    end
  end

  local has_default_artifact = vim.iter(artifacts):any(
    ---@param artifact MachReportRecordProps
    ---@return boolean
    function(artifact) return artifact.default end
  )
  local executables = {}
  for _, artifact in ipairs(artifacts) do
    if
      artifact.kind == 'bin'
      and artifact.out
      and artifact.default == has_default_artifact
    then
      table.insert(executables, vim.fs.joinpath(root, artifact.out))
    end
  end
  return dap_helpers.select_path(executables, 'Executable: ')
end

dap.record_dap {
  adapter = 'lldb',
  configurations = {
    {
      name = 'Debug (mach project)',
      program = dap_helpers.create_program_with_prompt_fallback(
        build_mach_project_executable
      ),
    },
  },
}
