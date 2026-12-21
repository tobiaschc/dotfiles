return {
  'goolord/alpha-nvim',
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },

  config = function()
    -- Set custom color for Python files
    require('nvim-web-devicons').set_icon {
      py = {
        icon = '',
        color = '#306988',
        -- color = '#a0ffff',
        name = 'PythonCustom',
      },
    }
    local alpha = require 'alpha'
    local theta = require 'alpha.themes.theta'
    local button = require('alpha.themes.dashboard').button

    theta.file_icons.provider = 'devicons'

    theta.header.val = {
      [[                                                    ]],
      [[ ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗ ]],
      [[ ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║ ]],
      [[ ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║ ]],
      [[ ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║ ]],
      [[ ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║ ]],
      [[ ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝ ]],
      [[                                                    ]],
    }

    theta.buttons.val = {
      { type = 'text', val = 'Quick links', opts = { hl = 'SpecialComment', position = 'center' } },
      { type = 'padding', val = 1 },
      button('e', '  New file', '<cmd>ene<CR>'),
      button('f', '  Find file', '<cmd>Telescope find_files<CR>'),
      button('g', '  Live grep', '<cmd>Telescope live_grep<CR>'),
      button('r', '  Recent files (all folders)', '<cmd>Telescope oldfiles<CR>'),
      button('c', '  Neovim config', "<cmd>lua require('telescope.builtin').find_files { cwd = vim.fn.stdpath 'config' }<CR>"),
      button('q', '  Quit', '<cmd>qa<CR>'),
    }

    -- lualine is disabled here, so hide the otherwise blank statusline
    local group = vim.api.nvim_create_augroup('alpha-statusline', { clear = true })
    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'AlphaReady',
      callback = function()
        vim.o.laststatus = 0
      end,
    })
    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'AlphaClosed',
      callback = function()
        vim.o.laststatus = 3
      end,
    })

    alpha.setup(theta.config)
  end,
}
