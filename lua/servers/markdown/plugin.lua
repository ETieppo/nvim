local plugins = require 'deps.plugins'
local LOCAL_REPOSITORY = vim.fs.normalize '~/scaled_markdown.nvim'

plugins.record {
  'etieppo/scaled_markdown',
  ft = 'markdown',
  dir = vim.uv.fs_stat(LOCAL_REPOSITORY) and LOCAL_REPOSITORY or nil,
  opts = {
    images = {
      sound = { enabled = true },
      enabled = false,
    },
    mods = {
      images = {},
      heading = {
        typeface = { font = 'Iceland Nerd Font:regular' },
        graphics = { font = 'Iceland Nerd Font:regular' },
      },
      inline_code = {
        bg = { '#00f6f4', '#9fe2ed' },
        fg = { '#000000' },
      },
    },
  },
}
