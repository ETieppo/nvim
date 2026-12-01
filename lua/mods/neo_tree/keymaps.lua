vim.keymap.set('n', '\\', function()
  if not require('core.window.registry').focus_open_side_panel() then
    require('neo-tree.command').execute {
      action = 'focus',
      reveal = true,
      dir = vim.fn.getcwd(),
    }
  end
end, {
  desc = 'Focus DBUI / Neotree reveal',
  silent = true,
})
