local os_mod = require 'deps.sys'

---@class ProjectBuildProps
---@field cmd string
---@field args string[]
---@field manifest string
---@field executable_pattern? string
---@field find_executables? fun(cmd: string, root: string): string[]

---@class DapHelpersModProps
local M = {}

---@return string
function M.ask_executable()
  return vim.fn.input('Executable: ', vim.fn.getcwd() .. '/', 'file')
end

---@param find_program fun(): string|table|nil
---@return fun(): string|table
function M.create_program_with_prompt_fallback(find_program)
  return function() return find_program() or M.ask_executable() end
end

---@param argv string[]
---@return vim.SystemCompleted|table
function M.run_debug_build(argv)
  local build = vim.system(argv, { text = true }):wait()
  if build.code == 0 then return build end

  vim.notify(
    ('%s %s failed:\n%s%s'):format(
      vim.fs.basename(argv[1]),
      table.concat(argv, ' ', 2),
      build.stderr or '',
      build.stdout or ''
    ),
    vim.log.levels.ERROR,
    { title = 'DAP' }
  )
  return require('dap').ABORT
end

---@param paths string[]
---@param prompt string
---@return string|table|nil
function M.select_path(paths, prompt)
  if #paths == 0 then return nil end

  local selected_path = require('dap.ui').pick_if_many(
    paths,
    prompt,
    ---@param path string
    ---@return string
    function(path) return vim.fn.fnamemodify(path, ':~:.') end
  )
  return selected_path or require('dap').ABORT
end

---@param project ProjectBuildProps
---@return fun(): string|table|nil
function M.create_project_executable_builder(project)
  return function()
    local cmd = os_mod.which(project.cmd)
    local root = vim.fn.getcwd()
    if
      not cmd
      or vim.fn.filereadable(vim.fs.joinpath(root, project.manifest)) == 0
    then
      return nil
    end

    local build = M.run_debug_build { cmd, unpack(project.args) }
    if build == require('dap').ABORT then return build end

    local executables = project.find_executables
        and project.find_executables(cmd, root)
      or {}
    if project.executable_pattern then
      for path in (build.stdout or ''):gmatch(project.executable_pattern) do
        table.insert(executables, vim.fs.joinpath(root, path))
      end
    end
    return M.select_path(executables, 'Executable: ')
  end
end

return M
