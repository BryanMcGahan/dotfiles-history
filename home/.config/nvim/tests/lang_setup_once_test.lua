-- setup() runs exactly once per plugin, even with a list of filetypes or a duplicate entry
local H = dofile 'tests/helpers.lua'
vim.cmd 'filetype plugin indent on'
local calls = 0
local src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim' -- already installed
local plugins = {
  { src = src, name = 'render-markdown.nvim', ft = { 'fooa', 'foob' }, setup = function() calls = calls + 1 end },
  { src = src, name = 'render-markdown.nvim', ft = 'fooc', setup = function() calls = calls + 1 end },
}
require('lang').setup_plugins(plugins)
for _, ft in ipairs { 'fooa', 'foob', 'fooc' } do
  vim.cmd.enew()
  vim.bo.filetype = ft
end
H.eq(calls, 1, 'setup called once')
H.finish()
