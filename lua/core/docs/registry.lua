local ignorable_registry = require 'utils.ignorable_registry'
local helpers = require 'utils.helpers'

---@class DocsModProps
local M = {}

local docs_registry = ignorable_registry.new()

---@param docs string[]
function M.record_docs(docs)
  for _, doc in ipairs(docs) do
    ignorable_registry.record(docs_registry, doc)
  end
end

---@param lang string
function M.docs_ignore(lang) ignorable_registry.ignore(docs_registry, lang) end

---@param lang string
---@param doc? string|string[]
---@return string[]
function M.get_lang_docs(lang, doc) return helpers.ensure_list(doc or lang) end

---@return string[]
function M.get_docs() return ignorable_registry.get_recorded(docs_registry) end

return M
