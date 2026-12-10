-- LSP progress notifications

local gh = require('config.pack').gh

vim.pack.add { gh 'j-hui/fidget.nvim' }
require('fidget').setup {}
