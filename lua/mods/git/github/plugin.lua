local plugins = require 'deps.plugins'

plugins.record {
  'folke/snacks.nvim',
  opts = { gh = {} },
  keys = {
    {
      '<leader>gp',
      function() Snacks.picker.gh_pr() end,
      desc = '[G]it [P]ull requests',
    },
    {
      '<leader>gi',
      function() Snacks.picker.gh_issue() end,
      desc = '[G]it [I]ssues',
    },
  },
}
