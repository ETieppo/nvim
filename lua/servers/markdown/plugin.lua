local plugins = require 'deps.plugins'
local LOCAL_REPOSITORY = vim.fs.normalize '~/scaled_markdown.nvim'
local p = require('core.theme.loader').get_theme_colors()

if not p then return end

plugins.record {
  'etieppo/scaled_markdown',
  ft = 'markdown',
  dir = vim.uv.fs_stat(LOCAL_REPOSITORY) and LOCAL_REPOSITORY or nil,
  opts = {
    images = { enabled = true },
    videos = {
      frame_rate = 60,
      sound = { enabled = true },
    },
    mods = {
      images = {},
      heading = {
        fg = { p.keyword, p.keywordAlt },
        typeface = { font = 'Iceland Nerd Font:regular' },
        graphics = { font = 'Iceland Nerd Font:regular' },
      },
      inline_code = {
        bg = { p.ornamentInactiveBg },
        fg = { p.ornamentInactiveFg },
      },
    },
  },
  config = function(_, opts)
    require('scaled_markdown').setup(opts)
    require('servers.markdown.images').skip_inlaid()
  end,
}
