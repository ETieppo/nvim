local plugins = require 'deps.plugins'

plugins.record {
  'etieppo/scaled_markdown',
  ft = 'markdown',
  opts = {
    mods = {
      heading = {
        typeface = { font = 'Iceland Nerd Font:regular' },
        graphics = { font = 'Iceland Nerd Font:regular' },
      },
    },
  },
}
