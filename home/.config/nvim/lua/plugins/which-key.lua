-- Shows pending keybinds

local gh = require('config.pack').gh

vim.pack.add { gh 'folke/which-key.nvim' }
require('which-key').setup {
  -- Delay between pressing a key and opening which-key (milliseconds)
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
  -- Document existing key chains
  spec = {
    { '<leader><tab>', group = 'tabs' },
    { '<leader>b', group = 'buffer' },
    { '<leader>c', group = 'code', mode = { 'n', 'x' } },
    { '<leader>f', group = 'file/find' },
    { '<leader>g', group = 'git', mode = { 'n', 'x' } },
    { '<leader>gh', group = 'hunks', mode = { 'n', 'x' } },
    { '<leader>q', group = 'quit/session' },
    { '<leader>s', group = 'search', mode = { 'n', 'x' } },
    { '<leader>u', group = 'ui' },
    { '<leader>w', group = 'windows' },
    { '<leader>x', group = 'diagnostics/quickfix' },
    { '[', group = 'prev' },
    { ']', group = 'next' },
    { 'g', group = 'goto' },
    { 'gs', group = 'surround', mode = { 'n', 'x' } },
    { 'ga', group = 'calls' },
    { 'z', group = 'fold' },
  },
}

-- Show keymaps that apply only to the current buffer (LSP, git, etc.)
vim.keymap.set('n', '<leader>?', function() require('which-key').show { global = false } end, { desc = 'Buffer keymaps (which-key)' })
