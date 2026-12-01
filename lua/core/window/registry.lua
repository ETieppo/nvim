---@class SidePanelProps
---@field name string
---@field filetypes string[]
---@field focus? fun(): boolean
---@field close? fun()

local M = {}

---@type table<string, SidePanelProps>
local recorded_side_panels = {}

---@param side_panel SidePanelProps
function M.record_side_panel(side_panel)
  recorded_side_panels[side_panel.name] = side_panel
end

---@param filetype string
---@return boolean
function M.is_side_panel_filetype(filetype)
  return vim.iter(vim.tbl_values(recorded_side_panels)):any(
    ---@param side_panel SidePanelProps
    ---@return boolean
    function(side_panel)
      return vim.list_contains(side_panel.filetypes, filetype)
    end
  )
end

---@return boolean
function M.focus_open_side_panel()
  for _, side_panel in pairs(recorded_side_panels) do
    if side_panel.focus and side_panel.focus() then return true end
  end
  return false
end

---@param name string
function M.close_other_side_panels(name)
  for other_name, side_panel in pairs(recorded_side_panels) do
    if other_name ~= name and side_panel.close then side_panel.close() end
  end
end

return M
