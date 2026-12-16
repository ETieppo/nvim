local toolchain = require 'servers.typescript.toolchain'

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Use the Angular template filetype for HTML in Angular workspaces',
  group = vim.api.nvim_create_augroup(
    'angular-template-filetype',
    { clear = true }
  ),
  pattern = 'html',
  nested = true,
  callback = function(event)
    if vim.fs.root(event.buf, toolchain.ANGULAR_ROOT_MARKERS) then
      vim.bo[event.buf].filetype = toolchain.ANGULAR_TEMPLATE_FILETYPE
    end
  end,
})
