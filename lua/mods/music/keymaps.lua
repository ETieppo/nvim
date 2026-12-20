local profile = require 'deps.profile'

if profile.is_max_profile() then
  vim.keymap.set(
    'n',
    '<leader>mn',
    function() require('mods.music.player').next() end,
    { desc = '[M]usic [N]ext' }
  )
  vim.keymap.set(
    'n',
    '<leader>mp',
    function() require('mods.music.player').previous() end,
    { desc = '[M]usic [P]revious' }
  )
  vim.keymap.set(
    'n',
    '<leader>mb',
    function() require('mods.music.player').restart() end,
    { desc = '[M]usic [B]ack to start' }
  )
  vim.keymap.set(
    'n',
    '<leader>mm',
    function() require('mods.music.player').toggle_pause() end,
    { desc = '[M]usic [M]ute (pause)' }
  )
  vim.keymap.set(
    'n',
    '<leader>mts',
    function() require('mods.music.player').toggle_shuffle() end,
    { desc = '[M]usic [T]oggle [S]huffle' }
  )
  vim.keymap.set(
    'n',
    '<leader>mks',
    function() require('mods.music.player').kill_soloist() end,
    { desc = '[M]usic [K]ill [S]oloist' }
  )
  vim.keymap.set(
    'n',
    '<leader>mqd',
    function()
      require('utils.async').run(
        require('mods.music.player').play_discover_weekly
      )
    end,
    { desc = '[M]usic [Q]ueue [D]iscover' }
  )
  vim.keymap.set(
    'n',
    '<leader>mqt',
    function() require('mods.music.picker').open_genre_queue() end,
    { desc = '[M]usic [Q]ueue [T]ype' }
  )
  vim.keymap.set(
    'n',
    '<leader>ms',
    function() require('mods.music.picker').open_search() end,
    { desc = '[M]usic [S]earch' }
  )
  vim.keymap.set(
    'n',
    '<leader>ml',
    function() require('mods.music.picker').open_liked() end,
    { desc = '[M]usic [L]iked songs' }
  )
  vim.keymap.set(
    'n',
    '<leader>ma',
    function() require('mods.music.picker').open_library() end,
    { desc = '[M]usic [A]ll' }
  )
  vim.keymap.set(
    'n',
    '<leader>mc',
    function() require('mods.music.picker').open_catalog() end,
    { desc = '[M]usic [C]atalog' }
  )
end
