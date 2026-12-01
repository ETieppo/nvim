---@type ThemeProps
local p = {
  bg = '#08080b',
  bg1 = '#0b0d16',
  bg2 = '#1a1a26',

  ornamentActiveFg = '#ff8a6a',
  ornamentActiveBg = '#3d221a',
  ornamentInactiveFg = '#9a3050',
  ornamentInactiveBg = '#260c16',

  errorFg = '#d15583',
  errorBg = '#1a0100',
  warningFg = '#9c8700',
  warnBg = '#171000',
  infoFg = '#7dcfff',
  infoBg = '#00262f',
  hintFg = '#85d0b7',
  hintBg = '#0c1618',
  debugFg = '#a77bdb',

  fg = '#787c99',
  fgDim = '#303040',

  keyword = '#ff461b',
  keywordAlt = '#d6406a',
  func = '#2a9aa0',
  types = '#6a8ae0',
  parameter = '#9a7ac0',
  property = '#7e86aa',
  variable = '#939cc5',
  constant = '#8a3a2a',
  builtin = '#bdeef5',
  strings = '#4f9a52',
  comment = '#3d4357',
  tag = '#00ecf3',
  tagAttr = '#556779',
}

require('core.theme.loader').load('peach', p)

return p
