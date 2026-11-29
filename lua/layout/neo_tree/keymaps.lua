vim.keymap.set('n', '\\', function()
  if not require('layout.database_manager.ui').focus() then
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
