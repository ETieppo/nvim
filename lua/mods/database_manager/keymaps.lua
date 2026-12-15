local profile = require 'deps.profile'

if profile.is_max_profile() then
  vim.keymap.set('n', '<leader>dbt', function()
    local ok, dbui = pcall(require, 'mods.database_manager.ui')
    if not ok then
      vim.notify(
        'Could not load dbui:\n' .. tostring(dbui),
        vim.log.levels.ERROR,
        { title = 'DBUI' }
      )
      return
    end

    dbui.toggle()
  end, { desc = '[D]ata [B]ase [T]oggle' })

  vim.keymap.set(
    'n',
    '<leader>dbcn',
    '<cmd>DBUIAddConnection<CR>',
    { desc = '[D]ata [B]ase [C]onnection [N]ew' }
  )
end
