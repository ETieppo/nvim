local toast_enums = require 'core.toast.enums'
local SweepDirectionEnum = require('mods.slimline.enums').SweepDirectionEnum

---@class SlimlineSweepStyleProps
---@field direction SweepDirectionEnum
---@field highlight string

local ToastEventEnum = toast_enums.ToastEventEnum
local UndoLimitEnum = toast_enums.UndoLimitEnum
local ERROR_SWEEP_HIGHLIGHT = 'SlimlineErrorSweep'
local INFO_SWEEP_HIGHLIGHT = 'SlimlineInfoSweep'
---@type table<UndoLimitEnum, SlimlineSweepStyleProps>
local SWEEP_STYLE_BY_UNDO_LIMIT = {
  [UndoLimitEnum.oldest] = {
    direction = SweepDirectionEnum.leftward,
    highlight = ERROR_SWEEP_HIGHLIGHT,
  },
  [UndoLimitEnum.newest] = {
    direction = SweepDirectionEnum.rightward,
    highlight = INFO_SWEEP_HIGHLIGHT,
  },
}
local sweep_group =
  vim.api.nvim_create_augroup('slimline-sweep', { clear = true })

vim.api.nvim_create_autocmd('User', {
  group = sweep_group,
  pattern = ToastEventEnum.undo_limit_reached,
  callback = function(event)
    local style = SWEEP_STYLE_BY_UNDO_LIMIT[event.data.limit]
    require('mods.slimline.sweep').play(style.direction, style.highlight)
  end,
})

vim.api.nvim_create_autocmd('User', {
  group = sweep_group,
  pattern = ToastEventEnum.buffer_not_modifiable,
  callback = function()
    require('mods.slimline.sweep').play(
      SweepDirectionEnum.both,
      ERROR_SWEEP_HIGHLIGHT
    )
  end,
})
