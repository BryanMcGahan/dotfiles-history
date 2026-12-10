-- Automatically detect and set indentation
-- https://github.com/NMAC427/guess-indent.nvim

local gh = require('config.pack').gh

vim.pack.add { gh 'NMAC427/guess-indent.nvim' }
require('guess-indent').setup {}
