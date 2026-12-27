local plugins = require 'deps.plugins'

---@type table<integer, { line_count: integer, last_change: integer }>
local edit_states = {}

local function rename_pair_after_normal_edit(event)
  local tag_configs = require 'nvim-ts-autotag.config.init'
  if not tag_configs:get(vim.bo[event.buf].filetype) then return end
  local line_count = vim.api.nvim_buf_line_count(event.buf)
  local previous = edit_states[event.buf]
    or { line_count = line_count, last_change = vim.fn.changenr() }
  if
    event.event == 'TextChanged'
    and line_count == previous.line_count
    and vim.fn.changenr() > previous.last_change
  then
    vim.cmd.undojoin()
    require('nvim-ts-autotag.internal').rename_tag()
  end
  edit_states[event.buf] = {
    line_count = line_count,
    last_change = math.max(vim.fn.changenr(), previous.last_change),
  }
end

plugins.record {
  'windwp/nvim-ts-autotag',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    require('nvim-ts-autotag').setup {
      opts = {
        enable_close = true,
        enable_rename = true,
        enable_close_on_slash = false,
      },
      per_filetype = {
        ['htmlangular'] = {
          enable_close = true,
        },
      },
    }
    vim.api.nvim_create_autocmd({ 'BufEnter', 'InsertLeave', 'TextChanged' }, {
      desc = 'Rename the tag pair after normal mode edits that keep every line',
      group = vim.api.nvim_create_augroup(
        'auto-tag-normal-rename',
        { clear = true }
      ),
      callback = rename_pair_after_normal_edit,
    })
  end,
}
