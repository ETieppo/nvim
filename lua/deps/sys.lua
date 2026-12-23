local OsNameEnum = require('deps.enums').OsNameEnum
local M = {}

local sysname = vim.uv.os_uname().sysname

---@type OsNameEnum|nil
local os_name = sysname == 'Darwin' and OsNameEnum.macos
  or sysname == 'Linux' and OsNameEnum.linux
  or sysname:find 'Windows' and OsNameEnum.windows
  or nil

local path_separator = package.config:sub(1, 1)
local path_list_separator = os_name == OsNameEnum.windows and ';' or ':'
local inherited_path = vim.env.PATH or ''

---@type table<string, boolean>|nil
local inherited_path_entries

---@type table<string, string|false>
local resolved_executables = {}

---@return OsNameEnum|nil
function M.get_name() return os_name end

---@return boolean
function M.is_macos() return os_name == OsNameEnum.macos end

---@return boolean
function M.is_linux() return os_name == OsNameEnum.linux end

---@return boolean
function M.is_windows() return os_name == OsNameEnum.windows end

---@param path string
---@return string
function M.rewrite_to_os_path(path) return (path:gsub('[/\\]', path_separator)) end

---@param path string
---@return string
function M.normalize_os_path(path) return (path:gsub('\\', '/')) end

---@param path string
---@return string|nil
function M.get_home_relative_path(path)
  local relative = path:match '^~[/\\](.*)$'
  if relative then return relative end
  if vim.fn.isabsolutepath(path) == 1 then return nil end
  return (path:gsub('^%.[/\\]', ''))
end

---@param path string
---@return string
function M.expand_home_path(path)
  local relative = M.get_home_relative_path(path)
  if not relative then return path end
  return vim.fs.joinpath(vim.uv.os_homedir() or '', relative)
end

---@param name string
---@return string|nil
local function find_executable_path(name)
  local path = vim.fn.exepath(name)

  if path == '' and M.is_macos() and vim.fn.executable 'xcrun' == 1 then
    local xcrun_output = M.read_program_stdout { 'xcrun', '--find', name }
    if xcrun_output then path = vim.trim(xcrun_output) end
  end

  if path == '' or vim.fn.executable(path) ~= 1 then return nil end
  return path
end

---@param name string
---@return string|nil
function M.which(name)
  local cached = resolved_executables[name]
  if cached ~= nil then return cached or nil end

  local path = find_executable_path(name)
  resolved_executables[name] = path or false
  return path
end

---@param name string
---@return boolean
function M.has_executable(name) return M.which(name) ~= nil end

function M.clear_cache() resolved_executables = {} end

---@param dir string
---@return boolean
function M.is_in_inherited_path(dir)
  if not inherited_path_entries then
    inherited_path_entries = {}
    for _, entry in
      ipairs(vim.split(inherited_path, path_list_separator, { plain = true }))
    do
      inherited_path_entries[vim.fs.normalize(entry)] = true
    end
  end
  return inherited_path_entries[vim.fs.normalize(dir)] == true
end

---@param dir string
---@param moves_to_front? boolean
---@return boolean
function M.add_to_path(dir, moves_to_front)
  if vim.fn.isdirectory(dir) == 0 then return false end
  local current_path = vim.env.PATH or ''
  local entries = vim.split(current_path, path_list_separator, { plain = true })

  if vim.list_contains(entries, dir) then
    if not moves_to_front or entries[1] == dir then return false end
    current_path = table.concat(
      vim.tbl_filter(function(entry) return entry ~= dir end, entries),
      path_list_separator
    )
  end
  vim.env.PATH = current_path == '' and dir
    or dir .. path_list_separator .. current_path

  M.clear_cache()
  return true
end

---@param argv string[]
---@return string|nil
function M.read_program_stdout(argv)
  local result = vim.system(argv, { text = true }):wait()
  if result.code ~= 0 then return nil end
  return result.stdout or ''
end

---@param name string
---@param args string[]
---@return string|nil
function M.read_executable_stdout(name, args)
  local path = M.which(name)
  return path and M.read_program_stdout { path, unpack(args) }
end

---@param command string
---@return string|nil
function M.read_command_output(command)
  local output = vim.fn.system(command)
  if vim.v.shell_error ~= 0 then return nil end
  return output
end

return M
