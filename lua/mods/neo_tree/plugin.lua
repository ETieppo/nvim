local plugins = require 'deps.plugins'

local FOLDER_ICON_KEYS = {
  'folder_closed',
  'folder_open',
  'folder_empty',
  'folder_empty_open',
}

---@return neotree.Component.Common.Icon
local function build_padded_folder_icons()
  local default_icon_config = require('neo-tree.defaults').default_component_configs.icon
    or {}
  local folder_icons = {}
  for _, key in ipairs(FOLDER_ICON_KEYS) do
    folder_icons[key] = default_icon_config[key] .. ' '
  end
  return folder_icons --[[@as neotree.Component.Common.Icon]]
end

---@module 'lazy'
---@type LazySpec
plugins.record {
  'nvim-neo-tree/neo-tree.nvim',
  dependencies = { 'MunifTanjim/nui.nvim' },
  version = '*',
  cmd = 'Neotree',
  opts = function()
    local sign_chars = require 'core.git.const'
    local git_symbols = {
      added = '',
      deleted = '',
      modified = '',
      renamed = '',
      untracked = sign_chars.unstaged,
      ignored = sign_chars.unstaged,
      unstaged = sign_chars.unstaged,
      conflict = sign_chars.unstaged,
      staged = sign_chars.staged,
    }
    local directory_git_symbols = vim.tbl_extend('force', git_symbols, {
      added = sign_chars.unstaged,
      deleted = sign_chars.unstaged,
      modified = sign_chars.unstaged,
      renamed = sign_chars.unstaged,
      conflict = '',
    })
    return {
      zindex = 100,
      hide_root_node = true,
      close_if_last_window = true,
      default_component_configs = {
        indent = { with_expanders = false },
        icon = build_padded_folder_icons(),
        git_status = { symbols = git_symbols },
      },
      renderers = {
        directory = {
          { 'indent' },
          { 'icon' },
          { 'current_filter' },
          {
            'container',
            content = {
              { 'name', zindex = 10 },
              {
                'symlink_target',
                zindex = 10,
                highlight = 'NeoTreeSymbolicLinkTarget',
              },
              { 'clipboard', zindex = 10 },
              {
                'diagnostics',
                errors_only = true,
                zindex = 20,
                align = 'right',
                hide_when_expanded = true,
              },
              {
                'git_status',
                symbols = directory_git_symbols,
                zindex = 10,
                align = 'right',
                hide_when_expanded = true,
              },
              { 'file_size', zindex = 10, align = 'right' },
              { 'type', zindex = 10, align = 'right' },
              { 'last_modified', zindex = 10, align = 'right' },
              { 'created', zindex = 10, align = 'right' },
            },
          },
        },
      },
      clipboard = {
        sync = 'global',
      },
      window = {
        position = 'left',
        width = 30,
        zindex = 100,
      },
      nesting_rules = {
        ['package.json'] = { pattern = '^package%.json$', files = { 'yarn*' } },
      },
      filesystem = {
        filtered_items = {
          visible = false,
          hide_dotfiles = false,
          hide_gitignored = false,
          hide_ignored = false,
          never_show = {
            '.DS_Store',
            '.git',
          },
        },
        group_empty_dirs = false,
        use_libuv_file_watcher = true,
        follow_current_file = { enabled = true },
      },
      buffers = {
        group_empty_dirs = false,
        show_unloaded = true,
      },
    } --[[@as neotree.Config]]
  end,
}
