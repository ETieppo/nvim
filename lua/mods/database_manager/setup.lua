local ui = require 'mods.database_manager.ui'
local DatabaseFiletypeEnum =
  require('mods.database_manager.enums').DatabaseFiletypeEnum

require('core.window.registry').record_side_panel {
  name = ui.SIDE_PANEL_NAME,
  filetypes = { DatabaseFiletypeEnum.drawer, DatabaseFiletypeEnum.result },
  focus = ui.focus,
}
require('core.buffer.registry').record_autosave_exclusion(ui.is_database_buffer)
