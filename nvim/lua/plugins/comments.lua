-- Easily comment visual regions/lines
return {
  'numToStr/Comment.nvim',
  config = function()
    -- A custom config function skips automatic opts handling, so setup() must be called explicitly
    -- Neovim 0.12 returns nil (no error) from get_parser when a buffer has no parser, which crashes Comment.nvim's treesitter lookup
    require('Comment').setup {
      pre_hook = function()
        local _, parser = pcall(vim.treesitter.get_parser, 0)
        if not parser then
          return vim.bo.commentstring
        end
      end,
    }
    local opts = { noremap = true, silent = true }
    vim.keymap.set('n', '<C-_>', require('Comment.api').toggle.linewise.current, opts)
    vim.keymap.set('n', '<C-c>', require('Comment.api').toggle.linewise.current, opts)
    vim.keymap.set('n', '<C-/>', require('Comment.api').toggle.linewise.current, opts)
    vim.keymap.set('v', '<C-_>', "<ESC><cmd>lua require('Comment.api').toggle.linewise(vim.fn.visualmode())<cr>", opts)
    vim.keymap.set('v', '<C-c>', "<ESC><cmd>lua require('Comment.api').toggle.linewise(vim.fn.visualmode())<cr>", opts)
    vim.keymap.set('v', '<C-/>', "<ESC><cmd>lua require('Comment.api').toggle.linewise(vim.fn.visualmode())<cr>", opts)
    -- Fix for json files by using jsonc
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'json',
      callback = function()
        vim.bo.filetype = 'jsonc'
      end,
    })
  end,
}
