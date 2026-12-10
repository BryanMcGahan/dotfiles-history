-- lua/plugins/init.lua: auto-loads plugin files and offers to remove plugins no file uses
local H = dofile 'tests/helpers.lua'
package.path = H.root .. '/tests/fixtures/lua/?.lua;' .. package.path
local P = require 'plugins'

-- Loading: alphabetical, skips init.lua and *.off, keeps going past a broken file
_G.order = {}
local errs = {}
local orig_notify = vim.notify
vim.notify = function(msg, level) if level == vim.log.levels.ERROR then table.insert(errs, msg) end end
P.load(H.root .. '/tests/fixtures/lua/fixplugins', 'fixplugins')
vim.notify = orig_notify
H.eq(_G.order, { 'a', 'b', 'd' }, 'alphabetical, init.lua and .off skipped, continues after broken file')
H.eq(#errs, 1, 'one error reported for the broken file')
H.ok(errs[1] and errs[1]:find('c_broken', 1, true), 'error names the broken file')
H.ok(P.had_errors, 'had_errors set')

-- Unused: plugins on disk that were not added this session
local fake = { { active = true, spec = { name = 'used' } }, { active = false, spec = { name = 'gone.nvim' } } }
local orig_get = vim.pack.get
vim.pack.get = function() return fake end
H.eq(P.unused(), { 'gone.nvim' }, 'unused lists inactive plugins')

-- Cleanup: asks, deletes only on yes, never when loading had errors
local deleted, asked
local orig_del, orig_confirm = vim.pack.del, vim.fn.confirm
vim.pack.del = function(names) deleted = names end
vim.fn.confirm = function() asked = true; return 1 end -- 1 = Yes
P.had_errors = true
P.clean_unused()
H.ok(not asked and deleted == nil, 'no prompt when a plugin file failed to load')
P.had_errors = false
P.clean_unused()
H.ok(asked, 'prompted')
H.eq(deleted, { 'gone.nvim' }, 'deleted after yes')
deleted, asked = nil, nil
vim.fn.confirm = function() asked = true; return 2 end -- 2 = No
P.clean_unused()
H.ok(asked and deleted == nil, 'nothing deleted after no')
fake[2].active = true; asked = nil
P.clean_unused()
H.ok(not asked, 'no prompt when nothing is unused')
vim.pack.get, vim.pack.del, vim.fn.confirm = orig_get, orig_del, orig_confirm
H.finish()
