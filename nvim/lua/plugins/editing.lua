return {
  -- Match counter next to search results; stops on :noh (<Esc>)
  {
    'kevinhwang91/nvim-hlslens',
    event = 'VeryLazy',
    config = function()
      require('hlslens').setup()

      local function jump(key)
        return function()
          -- pcall: "pattern not found" shouldn't raise a Lua error
          local ok, err = pcall(vim.cmd.normal, { vim.v.count1 .. key .. 'zzzv', bang = true })
          if not ok then
            vim.notify((tostring(err):gsub('^.-(E%d+:)', '%1')), vim.log.levels.WARN)
            return
          end
          require('hlslens').start()
        end
      end
      for _, key in ipairs { 'n', 'N' } do
        vim.keymap.set('n', key, jump(key), { desc = 'Search result (centered)' })
      end
      for _, key in ipairs { '*', '#', 'g*', 'g#' } do
        vim.keymap.set('n', key, key .. "<Cmd>lua require('hlslens').start()<CR>", { silent = true })
      end
    end,
  },

  -- Color the current line number by mode, using lualine's colors
  {
    'mawkler/modicator.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-lualine/lualine.nvim' },
    init = function()
      vim.o.cursorline = true -- required by modicator
      vim.o.cursorlineopt = 'number' -- highlight only the number, not the line
    end,
    config = function()
      local modicator = require 'modicator'

      -- modicator only takes lualine's colors for groups that don't exist yet,
      -- so drop the previous theme's NormalMode, InsertMode, etc.
      local function clear_mode_groups()
        for _, mode in ipairs(modicator.modes) do
          vim.api.nvim_set_hl(0, mode .. 'Mode', {})
        end
      end

      clear_mode_groups()
      modicator.setup { integration = { lualine = { mode_section = 'a' } } }

      vim.api.nvim_create_autocmd('ColorScheme', {
        group = vim.api.nvim_create_augroup('modicator-refresh', { clear = true }),
        -- Scheduled: the theme switcher updates lualine after the colorscheme
        callback = vim.schedule_wrap(function()
          clear_mode_groups()
          modicator.enable()
        end),
      })
    end,
  },
}
