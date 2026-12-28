local treesitter_mod = require 'core.treesitter.registry'
local utils_helpers = require 'utils.helpers'
local docs_mod = require 'core.docs.registry'
local deps_mod = require 'deps.deps_mod'

---@class LangDepsProps
---@field lang? string
---@field short? string|string[]
---@field depends_on? DependsOnReferencesProps
---@field deps? DepProps[]
---@field treesitter? string|string[]
---@field doc? string|string[]
---@field lsp? string
---@field filetypes? string[]

---@class RecordedLangProps : LangDepsProps
---@field lang string
---@field lsps string[]
---@field deps DepProps[]

---@class LangRegistryModProps
local M = {}

---@type table<string, RecordedLangProps>
local recorded_langs = {}

---@type vim.filetype.add.filetypes[]
local recorded_filetypes = {}

---@param lang LangDepsProps
function M.record_toolchain(lang)
  local lang_name = lang.lang or utils_helpers.get_caller_directory_name()
  docs_mod.record_docs(utils_helpers.ensure_list(lang.doc or lang_name))

  for _, treesitter_name in
    ipairs(utils_helpers.ensure_list(lang.treesitter or lang_name))
  do
    ---@cast treesitter_name string
    treesitter_mod.record_treesitter(treesitter_name)
  end

  recorded_langs[lang_name] = {
    lang = lang_name,
    short = lang.short,
    depends_on = lang.depends_on,
    deps = deps_mod.normalize_deps(lang_name, lang.deps or {}),
    treesitter = lang.treesitter,
    lsps = { lang.lsp or lang_name },
    filetypes = lang.filetypes,
  }
end

---@param filetypes vim.filetype.add.filetypes
function M.record_filetypes(filetypes)
  table.insert(recorded_filetypes, filetypes)
end

function M.apply_filetypes()
  for _, filetypes in ipairs(recorded_filetypes) do
    vim.filetype.add(filetypes)
  end
end

---@return table<string, RecordedLangProps>
function M.get_langs() return vim.tbl_extend('force', {}, recorded_langs) end

---@param name_or_short string
---@return RecordedLangProps|nil
function M.find_lang(name_or_short)
  return utils_helpers.find_by_name_or_short(recorded_langs, name_or_short)
end

---@param lang_name string
---@return string
function M.resolve_lsp_name(lang_name)
  local lang = recorded_langs[lang_name]
  return lang and lang.lsps[1] or lang_name
end

---@param lang_name string
---@param lsp_name string
function M.record_lsp_name(lang_name, lsp_name)
  local lang = recorded_langs[lang_name]
  if lang and not vim.list_contains(lang.lsps, lsp_name) then
    table.insert(lang.lsps, lsp_name)
  end
end

---@param lsp_config vim.lsp.Config|nil
---@param buffer integer
---@return boolean
local function is_buffer_inside_lang_workspace(lsp_config, buffer)
  if not lsp_config or not lsp_config.workspace_required then return true end
  return vim.fs.root(buffer, lsp_config.root_markers or {}) ~= nil
end

---@param filetype string
---@param buffer integer
---@return RecordedLangProps[]
function M.find_langs_for_buffer(filetype, buffer)
  return vim.tbl_filter(
    ---@param lang RecordedLangProps
    ---@return boolean
    function(lang)
      return vim.iter(lang.lsps):any(
        ---@param lsp_name string
        ---@return boolean
        function(lsp_name)
          local lsp_config = vim.lsp.config[lsp_name]
          local filetypes = lsp_config and lsp_config.filetypes or { lang.lang }
          return vim.list_contains(filetypes, filetype)
            and is_buffer_inside_lang_workspace(lsp_config, buffer)
        end
      )
    end,
    vim.tbl_values(recorded_langs)
  )
end

return M
