local gh = require('config.pack').gh

vim.pack.add { { src = gh 'catppuccin/nvim', name = 'catppuccin' } } -- repo is just "nvim", so name it

require('catppuccin').setup {
  background = {
    dark = 'macchiato',
  },
}

vim.cmd.colorscheme 'catppuccin-nvim'
