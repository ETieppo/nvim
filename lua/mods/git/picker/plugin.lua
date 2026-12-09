local plugins = require 'deps.plugins'

plugins.record {
  'folke/snacks.nvim',
  keys = {
    {
      '<leader>gs',
      function() Snacks.picker.git_status() end,
      desc = '[G]it [S]tatus',
    },
    {
      '<leader>gd',
      function() Snacks.picker.git_diff() end,
      desc = '[G]it [D]iff hunks',
    },
    {
      '<leader>gb',
      function() Snacks.picker.git_branches() end,
      desc = '[G]it [B]ranches',
    },
    {
      '<leader>gl',
      function() Snacks.picker.git_log() end,
      desc = '[G]it [L]og',
    },
  },
}
