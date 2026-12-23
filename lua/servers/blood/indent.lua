local lang_name = require('utils.helpers').get_this_directory_name()

local INDENTS_QUERY = [[
[
  (manifest_item)
  (struct_item)
  (enum_item)
  (service_item)
  (bundle_item)
  (layer_item)
  (trait_item)
  (impl_item)
  (block)
  (match_expr)
  (construct_expr)
  (list_expr)
  (parameters)
  (type_parameters)
  (type_arguments)
] @indent.begin

[
  "}"
  ")"
  "]"
] @indent.branch @indent.end
]]

vim.treesitter.query.set(lang_name, 'indents', INDENTS_QUERY)
