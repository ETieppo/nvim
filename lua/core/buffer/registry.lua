---@alias BufferExclusionProps fun(buffer: integer): boolean

local M = {}

---@type BufferExclusionProps[]
local recorded_autosave_exclusions = {}

---@param is_excluded BufferExclusionProps
function M.record_autosave_exclusion(is_excluded)
  table.insert(recorded_autosave_exclusions, is_excluded)
end

---@param buffer integer
---@return boolean
function M.is_autosave_excluded(buffer)
  return vim.iter(recorded_autosave_exclusions):any(
    ---@param is_excluded BufferExclusionProps
    ---@return boolean
    function(is_excluded) return is_excluded(buffer) end
  )
end

return M
