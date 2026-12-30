local plugins = require 'deps.plugins'

local INDEX_URL = 'https://documents.devdocs.io/%s/index.json'
local INDEX_CACHE_DIRECTORY = vim.fn.stdpath 'cache' .. '/devdocs_index'
local PRE_BLOCK_PATTERN = '<pre(%f[%s>][^>]*)>(.-)</pre>'
local PRE_LANGUAGE_PATTERN = 'data%-language="([^"]+)"'
local FRAGMENT_UNSAFE_CHAR_PATTERN = '[^%w%-._~]'

---@class DocIndexEntryProps
---@field name string
---@field path string
---@field type string

---@class DocIndexTypeProps
---@field name string

---@class DocIndexProps
---@field entries DocIndexEntryProps[]
---@field types DocIndexTypeProps[]

---@class DocEntryProps
---@field name string
---@field file string
---@field fragment? string

---@class DocSectionProps
---@field name string
---@field entries DocEntryProps[]

---@class LatestDocProps
---@field slug string
---@field version number[]

---@param html string
---@return string
local function wrap_pre_contents_in_code(html)
  return (
    html:gsub(PRE_BLOCK_PATTERN, function(attributes, contents)
      if contents:find '^%s*<code' then return nil end
      local language = attributes:match(PRE_LANGUAGE_PATTERN)
      local class = language and (' class="language-%s"'):format(language) or ''
      return ('<pre><code%s>%s</code></pre>'):format(class, contents)
    end)
  )
end

---@async
---@param slug string
---@return DocIndexProps|nil
local function load_doc_index(slug)
  local storage = require 'utils.storage'
  local cache_path = ('%s/%s.json'):format(INDEX_CACHE_DIRECTORY, slug)
  local cache_stat = vim.uv.fs_stat(cache_path)
  local db_stat = vim.uv.fs_stat(require('devdocs').GetDocDir(slug) .. '.json')
  if cache_stat and db_stat and cache_stat.mtime.sec >= db_stat.mtime.sec then
    return storage.read_json(cache_path) --[[@as DocIndexProps|nil]]
  end

  local response = require('utils.http').request_async {
    method = require('utils.enums').HttpMethodEnum.get,
    url = INDEX_URL:format(slug),
  }
  local index = require('utils.dtos').HttpResponseDto.is_success(response)
    and storage.decode_json(response.body)
  if not index then
    vim.notify.error(('Could not load the DevDocs index of %s'):format(slug))
    return nil
  end
  storage.write_json(cache_path, index, false)
  return index --[[@as DocIndexProps]]
end

---@async
---@param doc string
---@return Picker.Source|nil
local function doc_sections(doc)
  local index = load_doc_index(doc)
  if not index then return nil end

  local doc_dir = require('devdocs').GetDocDir(doc)
  ---@type table<string, DocEntryProps[]>
  local entries_by_type = {}
  for _, entry in ipairs(index.entries) do
    local path, fragment = entry.path:match '^([^#]*)#?(.*)$'
    local file = ('%s/%s.md'):format(doc_dir, path)
    if vim.uv.fs_stat(file) then
      entries_by_type[entry.type] = entries_by_type[entry.type] or {}
      table.insert(entries_by_type[entry.type], {
        name = entry.name,
        file = file,
        fragment = fragment ~= '' and fragment or nil,
      })
    end
  end

  ---@type DocSectionProps[]
  local sections = {}
  for _, type in ipairs(index.types) do
    if entries_by_type[type.name] then
      table.insert(
        sections,
        { name = type.name, entries = entries_by_type[type.name] }
      )
    end
  end
  return {
    prompt = ('Select Section (%s)'):format(doc),
    items = sections,
    should_keep_order = true,
    format = function(section)
      return ('%s (%d)'):format(section.name, #section.entries)
    end,
  }
end

---@param section DocSectionProps
---@return Picker.Source
local function section_entries(section)
  return {
    prompt = ('Select Entry (%s)'):format(section.name),
    items = section.entries,
    should_keep_order = true,
    format = function(entry) return entry.name end,
  }
end

---@async
---@param entry DocEntryProps
---@return string|nil path
local function open_doc_entry(entry)
  local path = require('core.telescope.picker'):readonly(entry.file)
  if not path or not entry.fragment then return path end

  local heading_pattern = '\\v^#+ \\V'
    .. vim.fn.escape(entry.name, '\\'):gsub('[^%w%s\\]', '\\\\\\?%0')
    .. '\\v\\s*$'
  if vim.fn.search(heading_pattern, 'cw') > 0 then return path end

  local encoded_fragment = entry.fragment:gsub(
    FRAGMENT_UNSAFE_CHAR_PATTERN,
    function(char) return ('%%%02X'):format(char:byte()) end
  )
  for _, fragment in ipairs { encoded_fragment, entry.fragment } do
    if vim.fn.search('\\V#' .. vim.fn.escape(fragment, '\\'), 'cw') > 0 then
      break
    end
  end
  return path
end

---@param slug string
---@return string
local function get_doc_base_name(slug) return slug:match '^[^~]+' end

---@return string[]
local function resolve_ensure_installed()
  local function version_of(slug)
    ---@type number[]
    local parts = {}
    for number in (slug:match '~(.+)$' or ''):gmatch '%d+' do
      parts[#parts + 1] = tonumber(number)
    end
    return parts
  end

  local function is_newer(a, b)
    for i = 1, math.max(#a, #b) do
      local x, y = a[i] or 0, b[i] or 0
      if x ~= y then return x > y end
    end
    return false
  end

  local wanted = require('core.docs.registry').get_docs()
  ---@type table<string, boolean>
  local pending = {}
  for _, name in ipairs(wanted) do
    if not name:find('~', 1, true) then pending[name] = true end
  end

  if next(pending) == nil then return wanted end

  ---@type table<string, LatestDocProps>
  local latest = {}
  for _, doc in ipairs(require('devdocs').GetAllDocs()) do
    local slug = doc.slug
    local base = get_doc_base_name(slug)
    if pending[base] then
      local version = version_of(slug)
      local current = latest[base]
      if not current or is_newer(version, current.version) then
        latest[base] = { slug = slug, version = version }
      end
    end
  end

  ---@type string[]
  local ensure_installed = {}
  for i, name in ipairs(wanted) do
    ensure_installed[i] = latest[name] and latest[name].slug or name
  end

  return ensure_installed
end

---@return table<string, string>
local function get_doc_directories()
  local docs_registry = require 'core.docs.registry'
  local lazy_plugins = require('lazy.core.config').plugins
  ---@type table<string, boolean>
  local installed_docs = {}
  for _, slug in ipairs(require('devdocs').GetInstalledDocs()) do
    installed_docs[get_doc_base_name(slug)] = true
  end
  ---@type table<string, string>
  local directories = {}
  for name, lang in pairs(require('core.toolchain.index').get_langs()) do
    local plugin_docs = lang.plugin_docs
    local has_installed_doc = vim
      .iter(docs_registry.get_lang_docs(name, lang.doc))
      :any(
        function(doc) return installed_docs[get_doc_base_name(doc)] == true end
      )
    if plugin_docs and lazy_plugins[plugin_docs.plugin] then
      directories[name] = vim.fs.joinpath(
        lazy_plugins[plugin_docs.plugin].dir,
        plugin_docs.directory
      )
    elseif not has_installed_doc then
      directories[name] = lang.docs_directory
    end
  end
  return directories
end

---@param steps Picker.Step[]
local function pick_buffer_doc(steps)
  local filetype = vim.bo.filetype
  local toolchain_index = require 'core.toolchain.index'
  local langs = toolchain_index.get_langs()
  local available_docs = vim.list_extend(
    vim.tbl_keys(get_doc_directories()),
    require('devdocs').GetInstalledDocs()
  )
  ---@type table<string, boolean>
  local doc_names = { [filetype] = true }
  for _, name in ipairs(toolchain_index.get_langs_by_filetype()[filetype] or {}) do
    doc_names[name] = true
    for _, doc in
      ipairs(require('core.docs.registry').get_lang_docs(name, langs[name].doc))
    do
      doc_names[doc] = true
    end
  end
  local buffer_docs = vim.tbl_filter(
    function(doc) return doc_names[get_doc_base_name(doc)] == true end,
    available_docs
  )
  require('core.telescope.picker'):find {
    prompt = 'Select Language',
    items = #buffer_docs > 0 and buffer_docs or available_docs,
    should_select_single = true,
    steps = steps,
  }
end

---@async
---@param doc string
---@return string|nil path
local function open_doc(doc)
  local picker = require 'core.telescope.picker'
  local doc_directory = get_doc_directories()[doc]
  if doc_directory then
    return picker:readonly {
      prompt = ('Docs (%s)'):format(doc),
      cwd = doc_directory,
    }
  end

  local sections = doc_sections(doc)
  if not sections then return nil end
  sections.steps = { section_entries, picker.find, open_doc_entry }
  return picker:find(sections)
end

---@param doc string
---@return string
local function get_doc_directory(doc)
  return get_doc_directories()[doc] or require('devdocs').GetDocDir(doc)
end

local function search_doc() pick_buffer_doc { open_doc } end

local function grep_doc()
  local picker = require 'core.telescope.picker'
  pick_buffer_doc { get_doc_directory, picker.grep, picker.readonly }
end

plugins.record {
  'maskudo/devdocs.nvim',
  extra = true,
  cmd = { 'DevDocs' },
  keys = {
    {
      '<leader>dds',
      mode = 'n',
      search_doc,
      desc = '[D]ev [D]ocs [S]earch',
    },
    {
      '<leader>ddi',
      mode = 'n',
      '<cmd>DevDocs install<cr>',
      desc = '[D]ev [D]ocs [I]nstall',
    },
    {
      '<leader>ddd',
      mode = 'n',
      '<cmd>DevDocs delete<cr>',
      desc = '[D]ev [D]ocs [D]elete',
    },
    {
      '<leader>ddg',
      mode = 'n',
      grep_doc,
      desc = '[D]ev [D]ocs [G]rep',
    },
  },
  config = function()
    local devdocs_docs = require 'devdocs.docs'
    local convert_html_to_markdown = devdocs_docs.ConvertHtmlToMarkdown
    -- TODO:
    -- FIX: pandoc >= 3.11 (jgm/pandoc#11810) reads <pre> without <code> as plain text with hard line breaks; drop this wrap once maskudo/devdocs.nvim wraps it upstream
    devdocs_docs.ConvertHtmlToMarkdown = function(
      html,
      output_file,
      callback
    )
      convert_html_to_markdown(
        wrap_pre_contents_in_code(html),
        output_file,
        callback
      )
    end
    local fetch_devdocs_metadata = devdocs_docs.FetchDevdocsMetadata
    -- TODO:
    -- FIX: devdocs.nvim calls the metadata callback inside the vim.system exit handler (fast event) and reads ensure_installed only after it, so it must run scheduled and be resolved once the metadata exists; drop this once maskudo/devdocs.nvim schedules it upstream
    devdocs_docs.FetchDevdocsMetadata = function(on_complete)
      fetch_devdocs_metadata(on_complete and vim.schedule_wrap(on_complete))
    end
    require('devdocs').setup(setmetatable({}, {
      __index = function(_, key)
        if key == 'ensure_installed' then return resolve_ensure_installed() end
      end,
    }))
  end,
}
