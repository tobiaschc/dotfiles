-- Reopen files at the last cursor position
vim.api.nvim_create_autocmd('BufReadPost', {
  group = vim.api.nvim_create_augroup('restore-cursor', { clear = true }),
  callback = function(args)
    -- Match by name: filetype isn't detected yet when this runs
    local name = vim.fs.basename(args.file)
    if name:match '^[A-Z]+_EDITMSG$' or name == 'MERGE_MSG' or name == 'git-rebase-todo' then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Keep splits equal when the terminal is resized
vim.api.nvim_create_autocmd('VimResized', {
  group = vim.api.nvim_create_augroup('resize-splits', { clear = true }),
  command = 'wincmd =',
})
