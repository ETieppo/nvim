local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

local MANIFEST_FILE = 'mach.toml'

lsp.record_lsp {
  cmd = { 'mach', 'lsp' },
  filetypes = { lang_name },
  root_dir = function(buffer, on_dir)
    local manifests = vim.fs.find(MANIFEST_FILE, {
      path = vim.fs.dirname(vim.api.nvim_buf_get_name(buffer)),
      upward = true,
      limit = math.huge,
    })

    on_dir(vim.fs.dirname(manifests[#manifests]))
  end,
}
