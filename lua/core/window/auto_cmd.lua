local DepsEventEnum = require('deps.enums').DepsEventEnum
local dashboard = require 'core.window.dashboard'
local window_registry = require 'core.window.registry'

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Close the dashboard when a side panel opens',
  callback = function(args)
    if window_registry.is_side_panel_filetype(args.match) then
      vim.schedule(dashboard.close_dashboard)
    end
  end,
})

vim.api.nvim_create_autocmd('User', {
  desc = 'Close the dashboard when a dependency install terminal opens',
  pattern = DepsEventEnum.install_terminal_opened,
  callback = dashboard.close_dashboard,
})
