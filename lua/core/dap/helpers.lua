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

return M
