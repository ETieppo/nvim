local plugins = require 'deps.plugins'

plugins.record {
  'etieppo/scaled_markdown',
  ft = 'markdown',
  opts = {
    mods = {
      heading = {
        typeface = { font = 'Iceland:regular' },
        graphics = { font = 'Iceland:regular' },
      },
    },
  },
}
