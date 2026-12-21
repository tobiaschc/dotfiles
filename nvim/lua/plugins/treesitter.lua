return { -- Highlight, edit, and navigate code
  'nvim-treesitter/nvim-treesitter',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    local ensure_installed = {
      'lua',
      'python',
      'javascript',
      'typescript',
      'vimdoc',
      'vim',
      'regex',
      'terraform',
      'sql',
      'dockerfile',
      'toml',
      'json',
      'java',
      'groovy',
      'go',
      'gitignore',
      'graphql',
      'yaml',
      'make',
      'cmake',
      'markdown',
      'markdown_inline',
      'bash',
      'tsx',
      'css',
      'html',
      'jinja',
      'jinja_inline',
    }

    require('nvim-treesitter').setup()
    -- The main branch ignores ensure_installed in setup(); install() skips parsers already present
    require('nvim-treesitter').install(ensure_installed)
    vim.treesitter.language.add('json', { filetype = 'jsonc' })
    -- Work around a Neovim 0.12 + nvim-treesitter markdown injection crash.
    -- This only disables fenced-code injections inside markdown.
    pcall(vim.treesitter.query.set, 'markdown', 'injections', '')
    pcall(vim.treesitter.query.set, 'markdown_inline', 'injections', '')

    vim.api.nvim_create_autocmd('FileType', {
      callback = function(args)
        local ok = pcall(vim.treesitter.start, args.buf)
        if ok and vim.bo[args.buf].filetype ~= 'ruby' then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
  -- There are additional nvim-treesitter modules that you can use to interact
  -- with nvim-treesitter. You should go explore a few and see what interests you:
  --
  --    - Incremental selection: Included, see `:help nvim-treesitter-incremental-selection-mod`
  --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
  --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
}
