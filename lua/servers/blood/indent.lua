local profile = require 'deps.profile'

local BRACKET_NODE_NAMES = {
  'manifest_item',
  'struct_item',
  'enum_item',
  'service_item',
  'bundle_item',
  'layer_item',
  'trait_item',
  'impl_item',
  'block',
  'match_expr',
  'construct_expr',
  'list_expr',
  'parameters',
  'type_parameters',
  'type_arguments',
}
local OFFICIAL_INDENTEXPR = "v:lua.require'blood.indent'.get(v:lnum)"

if profile.is_min_profile() then
  require('core.treesitter.registry').record_bracket_indents(BRACKET_NODE_NAMES)
else
  require('core.buffer.helpers').apply_lang_indentexpr(OFFICIAL_INDENTEXPR)
end
