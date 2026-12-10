local H = dofile 'tests/helpers.lua'
vim.opt.rtp:prepend(H.root)
H.capture_warnings()
vim.cmd.source(H.root .. '/init.lua')
vim.cmd 'filetype plugin indent on' -- normal startup does this after init.lua; -u NONE does not
H.restore_notify()

H.ok(package.loaded['render-markdown'] == nil, 'render-markdown not loaded at startup')
vim.cmd.edit 'tests/fixtures/sample.md'
H.ok(package.loaded['render-markdown'] ~= nil, 'render-markdown loaded on markdown FileType')
H.ok(vim.lsp.is_enabled 'marksman', 'marksman enabled')
H.ok(vim.lsp.is_enabled 'taplo', 'taplo enabled')
H.eq(require('lint').linters_by_ft.markdown, { 'markdownlint' }, 'markdown linter')
H.eq(require('conform').formatters_by_ft.markdown, { 'prettier' }, 'markdown formatter')
H.eq(#H.warnings, 0, 'no warnings at startup')

-- A linter whose program is not installed yet (Mason still downloading) is skipped, not an error
require('lint').linters.missing_tool = { cmd = 'no-such-binary-xyz', stdin = true, parser = function() return {} end }
require('lint').linters_by_ft.fakeft = { 'missing_tool' }
local ok, err = pcall(function()
  vim.cmd.enew()
  vim.bo.filetype = 'fakeft'
  vim.cmd.doautocmd 'BufEnter'
end)
H.ok(ok, 'missing linter binary does not error: ' .. tostring(err))
H.finish()
