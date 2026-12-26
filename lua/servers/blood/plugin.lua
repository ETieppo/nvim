local plugins = require 'deps.plugins'

local NVIM_RUNTIME_DIRECTORY = 'editors/nvim'

plugins.record {
  'anomalyco/blood',
  extra = true,
  lazy = true,
  init = function(plugin)
    vim.opt.rtp:prepend(vim.fs.joinpath(plugin.dir, NVIM_RUNTIME_DIRECTORY))
  end,
}
