local M = {}

---@param is_excluded fun(buffer: integer): boolean
---@return integer|nil
function M.find_most_recent_listed_buffer(is_excluded)
  local most_recent_buffer, most_recent_use = nil, -1
  for _, info in ipairs(vim.fn.getbufinfo { buflisted = 1 }) do
    if info.lastused > most_recent_use and not is_excluded(info.bufnr) then
      most_recent_buffer, most_recent_use = info.bufnr, info.lastused
    end
  end
  return most_recent_buffer
end

return M
