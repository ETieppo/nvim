local os_mod = require 'deps.sys'
local helpers = require 'utils.helpers'
local core_files = require 'core.files.helpers'

local M = {}

---@param source_path string
---@param path string
function M.move_file(source_path, path)
  local destination = core_files.prepare_destination(path, source_path)
  if not destination then return end
  if vim.fn.rename(source_path, destination) ~= 0 then
    vim.notify('Could not move ' .. source_path, vim.log.levels.ERROR)
    return
  end
  core_files.open_file(destination)
  vim.cmd 'bdelete! #'
end

---@param source_path string
---@param path string
function M.copy_file(source_path, path)
  local destination = core_files.prepare_destination(path, source_path)
  if not destination then return end
  if vim.uv.fs_copyfile(source_path, destination) then
    core_files.open_file(destination)
  else
    vim.notify('Error at file clone.', vim.log.levels.ERROR)
  end
end

---@param prompt string
---@param on_confirm fun(source_path: string, path: string)
---@param default? string
---@param cursor_column? integer
function M.prompt_destination_for_current_file(
  prompt,
  on_confirm,
  default,
  cursor_column
)
  local source_path = vim.fn.expand '%:p'
  if not default then
    default = source_path
    cursor_column = #source_path - #vim.fn.expand '%:t'
  end
  core_files.prompt_path(
    prompt,
    os_mod.normalize_os_path(default),
    cursor_column,
    function(path) on_confirm(source_path, path) end
  )
end

---@param file string
---@return string[]
function M.build_trash_command(file)
  if os_mod.is_macos() then
    return {
      'osascript',
      '-e',
      string.format('tell application "Finder" to delete POSIX file %q', file),
    }
  end
  if os_mod.is_windows() then
    return {
      'powershell',
      '-NoProfile',
      '-NonInteractive',
      '-Command',
      'Add-Type -AssemblyName Microsoft.VisualBasic; '
        .. "[Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile('"
        .. file:gsub("'", "''")
        .. "', 'OnlyErrorDialogs', 'SendToRecycleBin')",
    }
  end
  return { 'gio', 'trash', '--', file }
end

function M.trash_current_file()
  local file = vim.fn.expand '%:p'
  if file == '' then
    vim.notify('No file to trash', vim.log.levels.WARN)
    return
  end
  if not helpers.confirm('Trash file?\n' .. file, false) then return end

  local result = vim.system(M.build_trash_command(file), { text = true }):wait()
  if result.code ~= 0 then
    vim.notify(
      'Trash failed: ' .. (result.stderr or 'unknown error'),
      vim.log.levels.ERROR
    )
    return
  end
  Snacks.bufdelete { force = true }
  vim.notify.success('Trashed ' .. file)
end

return M
