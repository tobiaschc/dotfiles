-- Jupyter notebooks: .ipynb opens as py:percent text via the jupytext CLI (uv tool install jupytext);
-- :w converts it back with `jupytext --update`, which keeps the outputs of the existing notebook
return {
  dir = vim.fn.stdpath 'config',
  name = 'ipynb-local',
  lazy = false, -- the autocmds must exist before the first .ipynb is read
  config = function()
    local group = vim.api.nvim_create_augroup('IpynbLocal', {})

    vim.api.nvim_create_autocmd('BufReadCmd', {
      group = group,
      pattern = '*.ipynb',
      callback = function(args)
        local path = vim.fn.fnamemodify(args.file, ':p')
        local result = vim.system({ 'jupytext', '--to', 'py:percent', '--output', '-', path }, { text = true }):wait()
        if result.code ~= 0 then
          vim.notify('jupytext failed:\n' .. (result.stderr or ''), vim.log.levels.ERROR)
          return
        end
        -- acwrite: the buffer keeps the notebook name and :w goes through BufWriteCmd
        vim.bo[args.buf].buftype = 'acwrite'
        vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, vim.split(result.stdout, '\n', { trimempty = false }))
        vim.bo[args.buf].filetype = 'python'
        vim.bo[args.buf].modified = false
      end,
    })

    vim.api.nvim_create_autocmd('BufWriteCmd', {
      group = group,
      pattern = '*.ipynb',
      callback = function(args)
        local path = vim.fn.fnamemodify(args.file, ':p')
        local text = table.concat(vim.api.nvim_buf_get_lines(args.buf, 0, -1, false), '\n')
        local tmp = vim.fn.tempname() .. '.py'
        vim.fn.writefile(vim.split(text, '\n'), tmp)
        local result = vim.system({ 'jupytext', '--update', '--to', 'ipynb', '--output', path, tmp }, { text = true }):wait()
        vim.fn.delete(tmp)
        if result.code ~= 0 then
          vim.notify('jupytext failed, notebook not written:\n' .. (result.stderr or ''), vim.log.levels.ERROR)
          return
        end
        vim.bo[args.buf].modified = false
      end,
    })
  end,
}
