local uv_handle = require 'utils.uv_handle'
local SweepDirectionEnum = require('mods.slimline.enums').SweepDirectionEnum

---@class SlimlineSweepCellProps
---@field text string
---@field width integer
---@field highlight string

local M = {}
local FALLBACK_HIGHLIGHT = 'StatusLine'
local FRAME_INTERVAL_MS = 16
local SWEEP_DURATION_MS = 400
local BAND_WIDTH_RATIO = 0.25
---@type uv.uv_timer_t|nil
local sweep_timer = nil
---@type string|nil
local original_statusline = nil

---@param statusline string
---@return SlimlineSweepCellProps[]
local function capture_cells(statusline)
  local evaluated = vim.api.nvim_eval_statusline(statusline, {
    highlights = true,
    maxwidth = vim.o.columns,
  })
  local highlights = evaluated.highlights or {}
  local cells = {}
  local highlight_index = 1
  local byte_offset = 0
  for _, character in ipairs(vim.fn.split(evaluated.str, '\\zs')) do
    while
      highlights[highlight_index + 1]
      and highlights[highlight_index + 1].start <= byte_offset
    do
      highlight_index = highlight_index + 1
    end
    local highlight = highlights[highlight_index]
    cells[#cells + 1] = {
      text = character,
      width = vim.fn.strdisplaywidth(character),
      highlight = highlight and highlight.group or FALLBACK_HIGHLIGHT,
    }
    byte_offset = byte_offset + #character
  end
  return cells
end

---@param cells SlimlineSweepCellProps[]
---@param band_starts integer[]
---@param band_width integer
---@param sweep_highlight string
---@return string
local function render_frame(cells, band_starts, band_width, sweep_highlight)
  local parts = {}
  local column = 0
  local current_highlight = nil
  for _, cell in ipairs(cells) do
    local is_inside_band = false
    for _, band_start in ipairs(band_starts) do
      is_inside_band = is_inside_band
        or (
          column + cell.width > band_start
          and column < band_start + band_width
        )
    end
    local highlight = is_inside_band and sweep_highlight or cell.highlight
    if highlight ~= current_highlight then
      parts[#parts + 1] = '%#' .. highlight .. '#'
      current_highlight = highlight
    end
    parts[#parts + 1] = (cell.text:gsub('%%', '%%%%'))
    column = column + cell.width
  end
  return table.concat(parts)
end

local function stop()
  if sweep_timer then
    uv_handle.close(sweep_timer)
    sweep_timer = nil
  end
  if original_statusline then
    vim.go.statusline = original_statusline
    original_statusline = nil
    vim.cmd.redrawstatus()
  end
end

---@param direction SweepDirectionEnum
---@param highlight string
function M.play(direction, highlight)
  if sweep_timer then return end
  original_statusline = vim.go.statusline
  local cells = capture_cells(original_statusline)
  local bar_width = vim.o.columns
  local band_width = math.max(1, math.floor(bar_width * BAND_WIDTH_RATIO))
  local travel_width = bar_width + band_width
  local started_at = vim.uv.now()

  sweep_timer = assert(vim.uv.new_timer())
  sweep_timer:start(
    0,
    FRAME_INTERVAL_MS,
    vim.schedule_wrap(function()
      local progress = (vim.uv.now() - started_at) / SWEEP_DURATION_MS
      if progress >= 1 then
        stop()
        return
      end
      local head = math.floor(progress * travel_width)
      local band_starts = {}
      if direction ~= SweepDirectionEnum.leftward then
        band_starts[#band_starts + 1] = head - band_width
      end
      if direction ~= SweepDirectionEnum.rightward then
        band_starts[#band_starts + 1] = bar_width - head
      end
      vim.go.statusline =
        render_frame(cells, band_starts, band_width, highlight)
      vim.cmd.redrawstatus()
    end)
  )
end

return M
