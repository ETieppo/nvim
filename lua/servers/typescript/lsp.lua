local lsp = require 'core.lsp.registry'
local ripgrep = require 'utils.ripgrep'
local uv_handle = require 'utils.uv_handle'
local toolchain = require 'servers.typescript.toolchain'

local ANGULAR_LSP = 'angular'
local ANGULAR_SERVER = 'ngserver'
local KEEP_ALIVE_ON_REJECTION = '--unhandled-rejections=warn'
local DOCUMENT_HIGHLIGHT_METHOD = 'textDocument/documentHighlight'
local SCRIPT_FILES_GLOB = '*.{ts,tsx,mts,cts,js,jsx,mjs,cjs}'
local EXCLUDED_GLOBS = { '.git/', 'node_modules/' }
local REFRESH_DELAY_MS = 300

---@type table<integer, uv.uv_timer_t>
local pending_refreshes = {}

---@param client vim.lsp.Client
local function refresh_closed_file_errors(client)
  if not client.root_dir then return end

  local namespace = vim.lsp.diagnostic.get_namespace(client.id)

  if client:is_stopped() then return vim.diagnostic.reset(namespace) end

  vim.system(
    ripgrep.build_command(
      { '--files', '--glob', SCRIPT_FILES_GLOB },
      EXCLUDED_GLOBS
    ),
    {
      cwd = client.root_dir,
      text = true,
    },
    vim.schedule_wrap(
      ---@param listing vim.SystemCompleted
      function(listing)
        for _, diagnostic in
          ipairs(vim.diagnostic.get(nil, { namespace = namespace }))
        do
          local diagnosed_path = vim.api.nvim_buf_get_name(diagnostic.bufnr)
          if not vim.uv.fs_stat(diagnosed_path) then
            vim.diagnostic.reset(namespace, diagnostic.bufnr)
          end
        end

        for _, file in
          ipairs(vim.split(listing.stdout, '\n', { trimempty = true }))
        do
          local path = vim.fs.joinpath(client.root_dir, file)
          local uri = vim.uri_from_fname(path)

          if vim.fn.bufloaded(path) == 0 then
            client.rpc.request(
              'textDocument/diagnostic',
              {
                textDocument = { uri = uri },
              },
              ---@param report? lsp.DocumentDiagnosticReport
              function(_, report)
                if not report or not report.items then return end
                if vim.fn.bufloaded(path) == 1 then return end
                vim.lsp.diagnostic.on_publish_diagnostics(nil, {
                  uri = uri,
                  diagnostics = vim.tbl_filter(
                    ---@param item lsp.Diagnostic
                    ---@return boolean
                    function(item)
                      return item.severity
                        == vim.lsp.protocol.DiagnosticSeverity.Error
                    end,
                    report.items
                  ),
                }, { client_id = client.id })
              end
            )
          end
        end
      end
    )
  )
end

---@param buffer integer
---@param position lsp.Position
---@param encoding string
---@return boolean
local function is_template_literal_content(buffer, position, encoding)
  local line = vim.api.nvim_buf_get_lines(
    buffer,
    position.line,
    position.line + 1,
    false
  )[1] or ''
  local column = vim.str_byteindex(line, encoding, position.character, false)

  return line:sub(column, column) == '`'
end

---@param error? lsp.ResponseError
---@param highlights? lsp.DocumentHighlight[]
---@param context lsp.HandlerContext
local function highlight_symbol_under_cursor(error, highlights, context)
  local buffer = context.bufnr
  local highlight = vim.lsp.handlers[DOCUMENT_HIGHLIGHT_METHOD]
  local client = vim.lsp.get_client_by_id(context.client_id)
  local first_highlight = highlights and highlights[1]
  if
    not client
    or not first_highlight
    or not is_template_literal_content(
      buffer,
      first_highlight.range.start,
      client.offset_encoding
    )
  then
    return highlight(error, highlights, context)
  end

  local angular = vim.lsp.get_clients({
    bufnr = buffer,
    name = ANGULAR_LSP,
  })[1]
  if not angular or vim.api.nvim_get_current_buf() ~= buffer then return end

  local cursor = vim.api.nvim_win_get_cursor(0)
  local params = vim.lsp.util.make_position_params(0, angular.offset_encoding)

  angular:request(
    'textDocument/references',
    vim.tbl_extend('error', params, {
      context = { includeDeclaration = true },
    }),
    ---@param references? lsp.Location[]
    function(_, references, references_context)
      if
        vim.api.nvim_get_current_buf() ~= buffer
        or not vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(0))
      then
        return
      end

      highlight(
        nil,
        vim.tbl_filter(
          ---@param reference lsp.Location
          ---@return boolean
          function(reference)
            return vim.uri_to_fname(reference.uri)
                == vim.api.nvim_buf_get_name(buffer)
              and not is_template_literal_content(
                buffer,
                reference.range.start,
                angular.offset_encoding
              )
          end,
          references or {}
        ),
        references_context
      )
    end,
    buffer
  )
end

lsp.record_lsp {
  deps = {
    { install_command = 'bun i -g typescript' },
  },
  cmd = { 'tsc', '--lsp', '--stdio' },
  filetypes = toolchain.SCRIPT_FILETYPES,
  root_markers = {
    'jsconfig.json',
    'tsconfig.json',
    'package.json',
    '.git',
  },
  init_options = {
    hostInfo = 'neovim',
  },
  handlers = { [DOCUMENT_HIGHLIGHT_METHOD] = highlight_symbol_under_cursor },
  on_init = refresh_closed_file_errors,
  on_attach = function(client, buffer)
    local group = vim.api.nvim_create_augroup(
      'typescript-closed-file-errors',
      { clear = false }
    )

    vim.diagnostic.reset(vim.lsp.diagnostic.get_namespace(client.id), buffer)
    vim.api.nvim_clear_autocmds {
      group = group,
      buffer = buffer,
    }
    vim.api.nvim_create_autocmd({ 'BufWritePost', 'LspDetach' }, {
      group = group,
      buffer = buffer,
      callback = function(event)
        if event.data and event.data.client_id ~= client.id then return end

        local pending_refresh = pending_refreshes[client.id]
        if pending_refresh then uv_handle.close(pending_refresh) end
        pending_refreshes[client.id] = vim.defer_fn(
          function() refresh_closed_file_errors(client) end,
          REFRESH_DELAY_MS
        )
      end,
    })
  end,
}

lsp.record_lsp {
  name = 'oxlint',
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun i -g oxlint',
    },
  },
  cmd = { 'oxlint', '--lsp' },
  filetypes = toolchain.SCRIPT_FILETYPES,
  root_markers = {
    '.oxlintrc.json',
    '.oxlintrc.jsonc',
    'oxlint.config.ts',
    'package.json',
    '.git',
  },
}

lsp.record_lsp {
  name = 'emmet',
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun i -g @olrtg/emmet-language-server',
    },
  },
  cmd = { 'emmet-language-server', '--stdio' },
  filetypes = vim.list_extend(
    { 'javascriptreact', 'typescriptreact' },
    toolchain.MARKUP_FILETYPES
  ),
  root_markers = { '.git' },
  init_options = {
    showAbbreviationSuggestions = true,
    showExpandedAbbreviation = 'always',
    showSuggestionsAsSnippets = false,
  },
}

lsp.record_lsp {
  name = 'html',
  deps = {
    {
      depends_on = 'bun',
      install_command = 'bun i -g vscode-langservers-extracted',
    },
  },
  cmd = { 'vscode-html-language-server', '--stdio' },
  filetypes = toolchain.HTML_FILETYPES,
  root_markers = { 'package.json', '.git' },
  init_options = { provideFormatter = false },
  on_init = function(client)
    if
      client.root_dir
      and vim.fs.root(client.root_dir, toolchain.ANGULAR_ROOT_MARKERS)
    then
      client.server_capabilities.documentSymbolProvider = nil
    end
  end,
  on_attach = function(_, buffer)
    local enable_tag_renaming = vim.lsp.linked_editing_range.enable
    local group =
      vim.api.nvim_create_augroup('html-tag-renaming', { clear = false })

    vim.api.nvim_clear_autocmds {
      group = group,
      buffer = buffer,
    }
    vim.api.nvim_create_autocmd('TextChanged', {
      desc = 'Forget the tag pair so only insert mode edits are mirrored',
      group = group,
      buffer = buffer,
      callback = function()
        enable_tag_renaming(false, { bufnr = buffer })
        enable_tag_renaming(true, { bufnr = buffer })
      end,
    })
    enable_tag_renaming(true, { bufnr = buffer })
  end,
}

lsp.record_lsp {
  name = ANGULAR_LSP,
  deps = {
    {
      cmd = ANGULAR_SERVER,
      depends_on = 'bun',
      install_command = 'bun i -g @angular/language-server',
    },
  },
  cmd = function(dispatchers, config)
    local executable = vim.fn.exepath(ANGULAR_SERVER)
    local probe_location =
      vim.fs.dirname(vim.uv.fs_realpath(executable) or executable)

    return lsp.start_server(
      {
        ANGULAR_SERVER,
        '--stdio',
        '--tsProbeLocations',
        probe_location,
        '--ngProbeLocations',
        probe_location,
      },
      dispatchers,
      config,
      {
        BUN_OPTIONS = KEEP_ALIVE_ON_REJECTION,
        NODE_OPTIONS = KEEP_ALIVE_ON_REJECTION,
      }
    )
  end,
  filetypes = vim.list_extend({ 'typescript' }, toolchain.HTML_FILETYPES),
  root_markers = toolchain.ANGULAR_ROOT_MARKERS,
  workspace_required = true,
  on_attach = function(client, buffer)
    vim.keymap.set(
      'n',
      'grn',
      function() vim.lsp.buf.rename(nil, { name = client.name }) end,
      {
        buffer = buffer,
        desc = 'LSP: Re[n]ame',
      }
    )
  end,
}
