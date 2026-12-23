local helpers = require 'utils.helpers'

---@class LangBufferOptionsProps
---@field commentstring string
---@field indent_width? integer

---@class BufferHelpersModProps
local M = {}

---@param lang_options LangBufferOptionsProps
function M.apply_lang_buffer_options(lang_options)
  local lang_name = helpers.get_caller_directory_name()
  local indent_width = lang_options.indent_width
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup(
      lang_name .. '-buffer-options',
      { clear = true }
    ),
    pattern = lang_name,
    callback = function(args)
      local options = vim.bo[args.buf]
      options.commentstring = lang_options.commentstring
      if not indent_width then return end

      options.expandtab = true
      options.shiftwidth = indent_width
      options.softtabstop = indent_width
      options.tabstop = indent_width
    end,
  })
end

---@param indentexpr string
function M.apply_lang_indentexpr(indentexpr)
  local lang_name = helpers.get_caller_directory_name()
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup(
      lang_name .. '-indent',
      { clear = true }
    ),
    pattern = lang_name,
    callback = vim.schedule_wrap(function(args)
      if not vim.api.nvim_buf_is_valid(args.buf) then return end
      vim.bo[args.buf].indentexpr = indentexpr
    end),
  })
end

return M
