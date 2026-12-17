local lang_name = require('utils.helpers').get_this_directory_name()

local INDENTS_QUERY = [[
[
  (block)
  (declaration_block)
  (field_declaration_list)
  (tag_case_list)
  (initializer_list)
  (parameter_list)
  (argument_list)
  (asm_statement)
] @indent.begin

[
  "}"
  ")"
  "]"
] @indent.branch @indent.end
]]

vim.treesitter.query.set(lang_name, 'indents', INDENTS_QUERY)
