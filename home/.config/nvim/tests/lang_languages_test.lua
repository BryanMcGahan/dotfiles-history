-- The go, python and typescript/javascript language files are wired in
local H = dofile 'tests/helpers.lua'
vim.opt.rtp:prepend(H.root)
H.capture_warnings()
vim.cmd.source(H.root .. '/init.lua')
H.restore_notify()

for _, server in ipairs { 'gopls', 'pyright', 'ruff', 'vtsls', 'eslint' } do
  H.ok(vim.lsp.is_enabled(server), server .. ' enabled')
end

local fmt = require('conform').formatters_by_ft
H.eq(fmt.go, { 'goimports', 'gofumpt' }, 'go formatters')
H.eq(fmt.python, { 'ruff_organize_imports', 'ruff_format' }, 'python formatters')
for _, ft in ipairs { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' } do
  H.eq(fmt[ft], { 'prettier' }, ft .. ' formatter')
end

local lang = require('lang').load()
for _, p in ipairs { 'go', 'gomod', 'gosum', 'gowork', 'python', 'javascript', 'typescript', 'tsx', 'jsdoc' } do
  H.ok(vim.tbl_contains(lang.parsers, p), 'parser ' .. p)
end
for _, t in ipairs { 'goimports', 'gofumpt', 'prettier' } do
  H.ok(vim.tbl_contains(lang.tools, t), 'mason tool ' .. t)
end
H.eq(#H.warnings, 0, 'no warnings at startup')
H.finish()
