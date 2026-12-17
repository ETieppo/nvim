local lang_name = require('utils.helpers').get_this_directory_name()

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('solidity-indent', { clear = true }),
  pattern = lang_name,
  callback = vim.schedule_wrap(function(args)
    if not vim.api.nvim_buf_is_valid(args.buf) then return end
    vim.bo[args.buf].indentexpr = 'GetSolidityIndent()'
  end),
})
