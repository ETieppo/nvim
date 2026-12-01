local os_mod = require 'deps.sys'
local PROMPT_FILETYPE = 'snacks_input'

local M = {}

---@param cursor_column integer
function M.place_prompt_cursor(cursor_column)
  local prompt_buffer = vim.api.nvim_get_current_buf()
  if vim.bo[prompt_buffer].filetype ~= PROMPT_FILETYPE then return end
  vim.api.nvim_create_autocmd('InsertEnter', {
    buffer = prompt_buffer,
    once = true,
    callback = function()
      vim.schedule(function()
        if vim.api.nvim_get_current_buf() ~= prompt_buffer then return end
        vim.api.nvim_win_set_cursor(0, { 1, cursor_column })
      end)
    end,
  })
end

---@param prompt string
---@param default string
---@param cursor_column integer|nil
---@param on_confirm fun(path: string)
function M.prompt_path(prompt, default, cursor_column, on_confirm)
  vim.ui.input(
    { prompt = prompt, default = default, completion = 'file' },
    function(value)
      if value then on_confirm(value) end
    end
  )
  if cursor_column then M.place_prompt_cursor(cursor_column) end
end

---@param path string
---@param source_path? string
---@return string|nil
function M.prepare_destination(path, source_path)
  local destination = os_mod.rewrite_to_os_path(path)
  if destination == '' or destination == source_path then return nil end
  vim.fn.mkdir(vim.fn.fnamemodify(destination, ':h'), 'p')
  return destination
end

---@param path string
function M.open_file(path) vim.cmd('edit ' .. vim.fn.fnameescape(path)) end

---@param path string
function M.create_file(path)
  local destination = M.prepare_destination(path)
  if destination then M.open_file(destination) end
end

---@param buffer integer
function M.mark_buffer_as_readonly(buffer)
  vim.bo[buffer].readonly = true
  vim.bo[buffer].modifiable = false
  vim.diagnostic.enable(false, { bufnr = buffer })
end

return M
