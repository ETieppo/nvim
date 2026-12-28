local lang_name = require('utils.helpers').get_this_directory_name()

---@type string[]
local SYNTAX_RULES = {
  [[keyword zenoDeclare let var const function class enum interface]],
  [[keyword zenoModifier owned take strict unsafe private]],
  [[keyword zenoControl if else for in while break continue match case]],
  [[keyword zenoControl try except raise raises return import from as assert]],
  [[match zenoControl "^\s*\zstest\ze\s\+[\"']"]],
  [[keyword zenoWord and or not is]],
  [[keyword zenoConstant true false none]],
  [[keyword zenoSelf self]],
  [[keyword zenoType int float bool str list dict pointer]],
  [[keyword zenoType u8 u16 u32 u64 i8 i16 i32 f32]],
  [[match zenoTypeName "\<[A-Z][A-Za-z0-9_]*\>"]],
  [[match zenoCall "\<[a-z_][A-Za-z0-9_]*\ze("]],
  [[match zenoNumber "\<0[xX][0-9a-fA-F_]\+\>"]],
  [[match zenoNumber "\<0[bB][01_]\+\>"]],
  [[match zenoNumber "\<0[oO][0-7_]\+\>"]],
  [[match zenoNumber ]]
    .. [["\<[0-9][0-9_]*\(\.[0-9][0-9_]*\)\=\([eE][+-]\=[0-9]\+\)\="]],
  [[match zenoEscape contained "\\[ntr0\\\"']"]],
  [[region zenoPlaceholder contained matchgroup=zenoBrace start="{" ]]
    .. [[end="}" oneline ]]
    .. [[contains=zenoNumber,zenoCall,zenoWord,zenoConstant]],
  [[region zenoText start=+"+ skip=+\\.+ end=+"+ oneline contains=zenoEscape]],
  [[region zenoText start=+'+ skip=+\\.+ end=+'+ oneline contains=zenoEscape]],
  [[region zenoText start=+\<f"+ skip=+\\.+ end=+"+ oneline ]]
    .. [[contains=zenoEscape,zenoPlaceholder]],
  [[region zenoText start=+\<f'+ skip=+\\.+ end=+'+ oneline ]]
    .. [[contains=zenoEscape,zenoPlaceholder]],
  [[match zenoComment "#.*$" contains=@Spell]],
  [[region zenoInline matchgroup=zenoInlineEdge ]]
    .. [[start="^\z(\s*\).*\<inline\s\+\h\w*\s*{\s*$" end="^\z1}\s*$" ]]
    .. [[keepend]],
}

---@type table<string, string>
local HIGHLIGHT_LINKS = {
  zenoDeclare = 'Keyword',
  zenoInline = 'PreProc',
  zenoInlineEdge = 'Keyword',
  zenoModifier = 'StorageClass',
  zenoControl = 'Statement',
  zenoWord = 'Operator',
  zenoConstant = 'Constant',
  zenoSelf = 'Identifier',
  zenoType = 'Type',
  zenoTypeName = 'Type',
  zenoCall = 'Function',
  zenoNumber = 'Number',
  zenoEscape = 'SpecialChar',
  zenoBrace = 'Special',
  zenoText = 'String',
  zenoComment = 'Comment',
}

vim.api.nvim_create_autocmd('Syntax', {
  group = vim.api.nvim_create_augroup('zeno-highlight', { clear = true }),
  pattern = lang_name,
  callback = function(args)
    if vim.b[args.buf].current_syntax then return end

    for _, rule in ipairs(SYNTAX_RULES) do
      vim.cmd('syntax ' .. rule)
    end

    for group, link in pairs(HIGHLIGHT_LINKS) do
      vim.api.nvim_set_hl(0, group, {
        link = link,
        default = true,
      })
    end

    vim.b[args.buf].current_syntax = lang_name
  end,
})
