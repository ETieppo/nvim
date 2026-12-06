local async = require 'utils.async'
local library = require 'mods.music.library'
local music_config = require 'mods.music.toolchain'

---@class MusicCoverSlotProps
---@field row integer
---@field height integer

local M = {}
local CURRENT_COVER_SOURCE_SUFFIX = '#current'
---@type snacks.image.Placement[]
local cover_placements = {}

---@param window_height integer
---@return table<integer, MusicCoverSlotProps>
local function build_cover_slots(window_height)
  local neighbor_count = music_config.cover_neighbor_count
  local gap = music_config.cover_gap
  local current_height =
    math.floor(window_height * music_config.cover_current_height_ratio)
  local neighbor_height = math.max(
    1,
    math.floor(
      (window_height - current_height - 2 * neighbor_count * gap)
        / (2 * neighbor_count)
    )
  )
  local total_height = current_height
    + 2 * neighbor_count * (neighbor_height + gap)

  local slots = {}
  local row = math.max(0, math.floor((window_height - total_height) / 2)) + 1
  for offset = -neighbor_count, neighbor_count do
    local height = offset == 0 and current_height or neighbor_height
    slots[offset] = { row = row, height = height }
    row = row + height + gap
  end
  return slots
end

---@param placement snacks.image.Placement
---@param offset integer
local function center_cover(placement, offset)
  local window = placement:wins()[1]
  if not window then return end
  local width = vim.api.nvim_win_get_width(window)
  local height = vim.api.nvim_win_get_height(window)

  local first_line = vim.api.nvim_buf_get_lines(placement.buf, 0, 1, false)[1]
  if
    vim.api.nvim_buf_line_count(placement.buf) ~= height
    or #first_line ~= width
  then
    local blank_lines = {}
    for row = 1, height do
      blank_lines[row] = string.rep(' ', width)
    end
    vim.bo[placement.buf].modifiable = true
    vim.api.nvim_buf_set_lines(placement.buf, 0, -1, false, blank_lines)
    vim.bo[placement.buf].modifiable = false
  end

  local slot = build_cover_slots(height)[offset]
  placement.opts.max_height = slot.height
  local size = placement:state().loc
  local top_row = slot.row + math.floor((slot.height - size.height) / 2)
  local left_column = math.floor((width - size.width) / 2)
  placement.opts.pos = { top_row, left_column }
  placement.opts.range = {
    top_row,
    left_column,
    math.min(height, top_row + size.height - 1),
    left_column,
  }
end

---@param bufnr integer
---@param tracks table<integer, TrackDto>
local function place_covers(bufnr, tracks)
  local previous_placements = cover_placements
  cover_placements = {}
  for offset, track in pairs(tracks) do
    if track.cover_url then
      local source = offset == 0
          and track.cover_url .. CURRENT_COVER_SOURCE_SUFFIX
        or track.cover_url
      cover_placements[#cover_placements + 1] =
        Snacks.image.placement.new(bufnr, source, {
          inline = true,
          conceal = true,
          auto_resize = true,
          on_update_pre = function(placement) center_cover(placement, offset) end,
        })
    end
  end
  for _, placement in ipairs(previous_placements) do
    placement:close()
  end
end

---@param previewer table
---@param tracks table<integer, TrackDto>
function M.preview(previewer, tracks)
  if not Snacks.image.supports_terminal() then return end
  local bufnr = previewer.state.bufnr
  place_covers(bufnr, tracks)

  local function is_still_previewed()
    return previewer.state ~= nil
      and previewer.state.bufnr == bufnr
      and vim.api.nvim_buf_is_valid(bufnr)
  end

  async.run(function()
    async.sleep(music_config.cover_fetch_delay_ms)
    for distance = 0, music_config.cover_neighbor_count do
      local has_new_cover = false
      for _, offset in
        ipairs(distance == 0 and { 0 } or { -distance, distance })
      do
        if not is_still_previewed() then return end
        local track = tracks[offset]
        if track and not track.cover_url then
          has_new_cover = library.resolve_cover_url(track) ~= nil
            or has_new_cover
        end
      end
      if not is_still_previewed() then return end
      if has_new_cover then place_covers(bufnr, tracks) end
    end
  end)
end

return M
