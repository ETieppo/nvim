local core_buffer = require 'core.buffer.buffer'

local M = {}

function M.delete_current_buffer_keeping_window()
  local current_buffer = vim.api.nvim_get_current_buf()
  local replacement_buffer = core_buffer.find_most_recent_listed_buffer(
    function(buffer) return buffer == current_buffer end
  )
  if replacement_buffer then
    vim.api.nvim_set_current_buf(replacement_buffer)
  end
  vim.cmd('bdelete ' .. current_buffer)
end

return M
