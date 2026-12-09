local plugins = require 'deps.plugins'

---@class (partial) GitsignsSignProps : Gitsigns.SignConfig

---@class (partial) GitsignsOptsProps : Gitsigns.Config
---@field signs? table<Gitsigns.SignType, GitsignsSignProps>
---@field signs_staged? table<Gitsigns.SignType, GitsignsSignProps>

---@param direction 'next'|'prev'
---@param diff_key string
---@return fun()
local function navigate_to_hunk(direction, diff_key)
  return function()
    if vim.wo.diff then
      vim.cmd.normal { diff_key, bang = true }
      return
    end
    require('gitsigns').nav_hunk(direction)
  end
end

---@module 'lazy'
---@type LazySpec
plugins.record {
  'lewis6991/gitsigns.nvim',
  dependencies = { 'nvim-lua/plenary.nvim' },
  event = { 'BufReadPost', 'BufNewFile' },
  keys = {
    {
      ']c',
      navigate_to_hunk('next', ']c'),
      desc = 'Next git [C]hange',
    },
    {
      '[c',
      navigate_to_hunk('prev', '[c'),
      desc = 'Prev git [C]hange',
    },
    {
      '<leader>gB',
      function() require('gitsigns').toggle_current_line_blame() end,
      desc = '[G]it [B]lame toggle',
    },
  },
  ---@module 'gitsigns'
  ---@return GitsignsOptsProps
  opts = function()
    local sign_chars = require 'core.git.const'
    return {
      signs = {
        add = { text = sign_chars.unstaged },
        change = { text = sign_chars.unstaged },
        delete = { text = sign_chars.unstaged },
        topdelete = { text = sign_chars.unstaged },
        changedelete = { text = sign_chars.unstaged },
        untracked = { text = sign_chars.unstaged },
      },
      signs_staged = {
        add = { text = sign_chars.staged },
        change = { text = sign_chars.staged },
        delete = { text = sign_chars.staged },
        topdelete = { text = sign_chars.staged },
        changedelete = { text = sign_chars.staged },
        untracked = { text = sign_chars.staged },
      },
    }
  end,
}
