-- Highlight todo, notes, etc in comments

local gh = require('config.pack').gh

vim.pack.add { gh 'folke/todo-comments.nvim' }
require('todo-comments').setup { signs = false }

vim.keymap.set('n', ']t', function() require('todo-comments').jump_next() end, { desc = 'Next Todo Comment' })
vim.keymap.set('n', '[t', function() require('todo-comments').jump_prev() end, { desc = 'Previous Todo Comment' })
vim.keymap.set('n', '<leader>st', function() Snacks.picker.todo_comments() end, { desc = 'Todo' })
vim.keymap.set('n', '<leader>sT', function() Snacks.picker.todo_comments { keywords = { 'TODO', 'FIX', 'FIXME' } } end, { desc = 'Todo/Fix/Fixme' })
