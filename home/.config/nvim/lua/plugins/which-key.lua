-- Shows pending keybinds

local gh = require('config.pack').gh

vim.pack.add { gh 'folke/which-key.nvim' }
require('which-key').setup {
  -- Delay between pressing a key and opening which-key (milliseconds)
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
  -- Document existing key chains
  spec = {
    { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
    { '<leader>t', group = '[T]oggle' },
    { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } }, -- Enable gitsigns recommended keymaps first
    { '<leader>g', group = '[G]it', mode = { 'n', 'x' } },
    { 'gr', group = 'LSP Actions', mode = { 'n' } },
    { '<leader>b', group = '[B]uffer' },
    { '<leader>c', group = '[C]ode', mode = { 'n', 'x' } },
    { '<leader>w', group = '[W]indow' },
    { 's', group = 'Surround', mode = { 'n', 'x' } },
  },
}

-- Show keymaps that apply only to the current buffer (LSP, git, etc.)
vim.keymap.set('n', '<leader>?', function() require('which-key').show { global = false } end, { desc = 'Buffer keymaps (which-key)' })
