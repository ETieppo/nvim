require('core.window.registry').record_side_panel {
  name = 'neo_tree',
  filetypes = { 'neo-tree' },
  close = function() vim.cmd 'Neotree close' end,
}
