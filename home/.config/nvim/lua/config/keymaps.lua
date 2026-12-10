-- General keymaps. Plugin-specific keymaps live in that plugin's file.
-- See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })

vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Exit terminal mode with <Esc><Esc> (may not work in all terminals/tmux; <C-\><C-n> always does)
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Use CTRL+<hjkl> to switch between windows. See `:help wincmd`
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Some terminals can't send these distinct keycodes
-- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
-- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
-- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
-- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

-- Switch between buffers (shown as tabs in the tab bar)
vim.keymap.set('n', '<S-h>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
vim.keymap.set('n', '<S-l>', '<cmd>bnext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<leader>bb', '<cmd>e #<CR>', { desc = 'Switch to other [B]uffer' })



-- Keep the selection after indenting
vim.keymap.set('x', '<', '<gv', { desc = 'Indent left' })
vim.keymap.set('x', '>', '>gv', { desc = 'Indent right' })

-- Windows
vim.keymap.set('n', '<leader>-', '<C-w>s', { desc = 'Split window below' })
vim.keymap.set('n', '<leader>|', '<C-w>v', { desc = 'Split window right' })
vim.keymap.set('n', '<leader>wd', '<C-w>c', { desc = '[W]indow [D]elete' })

-- Diagnostics
vim.keymap.set('n', '<leader>cd', vim.diagnostic.open_float, { desc = '[C]ode line [D]iagnostics' })

-- Toggles
vim.keymap.set('n', '<leader>td', function() vim.diagnostic.enable(not vim.diagnostic.is_enabled()) end, { desc = '[T]oggle [D]iagnostics' })
vim.keymap.set('n', '<leader>tn', function() vim.o.relativenumber = not vim.o.relativenumber end, { desc = '[T]oggle relative line [N]umbers' })
vim.keymap.set('n', '<leader>ts', function() vim.o.spell = not vim.o.spell end, { desc = '[T]oggle [S]pell check' })
