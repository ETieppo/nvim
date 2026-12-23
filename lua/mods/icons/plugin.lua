local plugins = require 'deps.plugins'

---@class IconOverwriteProps
---@field file_type string
---@field color string

---@class IconLangDefinition
---@field icon_prefix string
---@field suffix string
---@field icon string

---@class CustomIconDefinition
---@field icon string
---@field color string
---@field name string

---@type IconOverwriteProps[]
local type_colors = {
  { file_type = 'adapter', color = '#8D6E63' },
  { file_type = 'component', color = '#1976D3' },
  { file_type = 'consumer', color = '#80CBC4' },
  { file_type = 'controller', color = '#42A5F5' },
  { file_type = 'decorator', color = '#C0CA33' },
  { file_type = 'directive', color = '#AB48BC' },
  { file_type = 'dto', color = '#9A5B13' },
  { file_type = 'const', color = '#9A5B13' },
  { file_type = 'enum', color = '#4F46E5' },
  { file_type = 'entity', color = '#BCAAA4' },
  { file_type = 'event', color = '#F06292' },
  { file_type = 'exception', color = '#FF8A80' },
  { file_type = 'filter', color = '#26C6DA' },
  { file_type = 'gateway', color = '#5C6BC0' },
  { file_type = 'guard', color = '#44A047' },
  { file_type = 'interceptor', color = '#26A69A' },
  { file_type = 'interface', color = '#90A4AE' },
  { file_type = 'listener', color = '#F48FB1' },
  { file_type = 'plugin', color = '#8B5CF6' },
  { file_type = 'middleware', color = '#7E57C2' },
  { file_type = 'module', color = '#ac0000' },
  { file_type = 'mod', color = '#ac0000' },
  { file_type = 'init', color = '#ac0000' },
  { file_type = 'index', color = '#ac0000' },
  { file_type = 'main', color = '#ac0000' },
  { file_type = 'loader', color = '#ac0000' },
  { file_type = 'pipe', color = '#e63300' },
  { file_type = 'processor', color = '#FFB74D' },
  { file_type = 'log', color = '#FFB74D' },
  { file_type = 'logger', color = '#FFB74D' },
  { file_type = 'provider', color = '#FFE082' },
  { file_type = 'repository', color = '#78909C' },
  { file_type = 'resolver', color = '#FFC0CB' },
  { file_type = 'schema', color = '#A1887F' },
  { file_type = 'service', color = '#FFCA29' },
  { file_type = 'strategy', color = '#66BB6A' },
  { file_type = 'subscriber', color = '#4DD0E1' },
  { file_type = 'factory', color = '#ff008a' },
  { file_type = 'cmd', color = '#ff008a' },
  { file_type = 'command', color = '#ff008a' },
  { file_type = 'container', color = '#005c62' },
  { file_type = 'spec', color = '#00faef' },
  { file_type = 'test', color = '#00faef' },
  { file_type = 'modal', color = '#3346fc' },
  { file_type = 'helper', color = '#8bc34a' },
  { file_type = 'util', color = '#8bc34a' },
  { file_type = 'lib', color = '#8bc34a' },
  { file_type = 'library', color = '#8bc34a' },
  { file_type = 'page', color = '#FF7043' },
  { file_type = 'setup', color = '#565c16' },
  { file_type = 'prop', color = '#9A5B13' },
  { file_type = 'layout', color = '#3346fc' },
  { file_type = 'context', color = '#44A047' },
  { file_type = 'anim', color = '#ff008a' },
  { file_type = 'animation', color = '#ff008a' },
  { file_type = 'frag', color = '#8B5CF6' },
  { file_type = 'fragment', color = '#8B5CF6' },
}

---@type IconLangDefinition[]
local apply_langs = {
  { suffix = 'rs', icon_prefix = 'Rust', icon = '\u{E68B}' },
  { suffix = 'ts', icon_prefix = 'Nest', icon = '\u{E83B}' },
  { suffix = 'lua', icon_prefix = 'Lua', icon = '\u{E620}' },
  { suffix = 'go', icon_prefix = 'Go', icon = '\u{E65e}' },
  { suffix = 'fnl', icon_prefix = 'Fennel', icon = '\u{E6af}' },
}

local KOF_ICON = {
  icon = '\u{100001}',
  color = '#FFFFFF',
  name = 'Kof',
}

---@type CustomIconDefinition[]
local custom_icons = {
  tl = {
    icon = '\u{100000}',
    color = '#00B1BC',
    name = 'Teal',
  },
  kof = KOF_ICON,
  kf = KOF_ICON,
  ['ng-template'] = {
    icon = '\u{E83B}',
    color = '#ac0000',
    name = 'NestTemplate',
  },
  -- TODO: when blood gets official icon, replace it
  blood = {
    color = '#dc1f3a',
    icon = '\u{e275}',
    name = 'blood',
  },
}

local function pad_devicons(devicons)
  local padded_icons = {}
  for _, icon_props in pairs(devicons.get_icons()) do
    if not padded_icons[icon_props] then
      icon_props.icon = icon_props.icon .. ' '
      padded_icons[icon_props] = true
    end
  end
end

local function build_language_icons()
  local icons = {}
  for _, lang in ipairs(apply_langs) do
    for _, type_color in ipairs(type_colors) do
      for _, suf in ipairs { '', 's' } do
        local ft = type_color.file_type
        local file_type = (suf == 's' and ft:match 'y$')
            and ft:sub(1, -2) .. 'ies'
          or ft .. suf
        icons[file_type .. '.' .. lang.suffix] = {
          icon = lang.icon,
          color = type_color.color,
          name = lang.icon_prefix .. file_type:gsub('^%l', string.upper),
        }
      end
    end
  end
  return icons
end

plugins.record {
  'DaikyXendo/nvim-material-icon',
  enabled = vim.g.have_nerd_font,
  lazy = true,
  main = 'nvim-web-devicons',
  opts = function()
    return {
      default = true,
      color_icons = true,
      override = custom_icons,
      override_by_extension = vim.tbl_extend(
        'force',
        build_language_icons(),
        custom_icons
      ),
    }
  end,
  config = function(_, opts)
    local devicons = require 'nvim-web-devicons'
    devicons.setup(opts)
    pad_devicons(devicons)
  end,
}
