local plugins = require 'deps.plugins'

plugins.record {
  'etieppo/scaled_markdown',
  ft = 'markdown',
  dir = '~/scaled_markdown.nvim/',
  opts = {
    images = { enabled = false },
    mods = {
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

