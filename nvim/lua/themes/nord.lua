return {
  'gbprod/nord.nvim',
  lazy = true,
  priority = 1000,
  config = function()
    require('nord').setup {
      transparent = true, -- use the terminal's (darker) background
      styles = {
        comments = { italic = false },
        bufferline = { modified = { italic = false } },
      },
      on_highlights = function(highlights, colors)
        -- Visible line between splits
        highlights.WinSeparator = { fg = colors.polar_night.brightest }
        -- Follow the editor background instead of painting their own
        local groups = { 'TabLine', 'TabLineFill', 'TabLineSel', 'SignColumn', 'NormalFloat', 'FloatBorder', 'FloatTitle' }
        for _, group in ipairs(groups) do
          highlights[group] = vim.tbl_extend('force', highlights[group] or {}, { bg = 'NONE' })
        end
        -- No background behind inline diagnostics
        for _, level in ipairs { 'Error', 'Warn', 'Info', 'Hint' } do
          local group = 'DiagnosticVirtualText' .. level
          highlights[group] = vim.tbl_extend('force', highlights[group] or {}, { bg = 'NONE' })
        end
      end,
    }

    -- Colorscheme is applied by the theme switcher

    -- Toggle background transparency
    local style = require 'functions.style'
    local transparency_default = true

    vim.keymap.set('n', '<leader>tb', function()
      transparency_default = not transparency_default
      style.toggle_transparency { color_scheme = 'nord', transparent = transparency_default, bg_color = '#282c34' }
    end, {
      noremap = true,
      silent = true,
      desc = '[T]oggle [B]ackground transparency',
    })
  end,
}
