local H = dofile 'tests/helpers.lua'
H.capture_warnings()
local L = require 'lang'

local m = L.load 'tests/fixtures/lang_ok'
H.eq(m.servers.foo, { cmd = { 'a' }, settings = { x = 1 } }, 'servers deep-merged')
H.eq(m.tools, { 't1', 't2' }, 'tools deduped')
H.eq(m.formatters.md, { 'f1', 'f2' }, 'formatters merged per ft')
H.eq(m.linters.md, { 'l1' }, 'linters')
H.eq(m.parsers, { 'p1', 'p2' }, 'parsers deduped')
H.eq(#m.plugins, 1, 'one plugin')
H.eq(m.plugins[1] and m.plugins[1].name, 'plug.nvim', 'plugin name defaults to repo name')
H.eq(#H.warnings, 0, 'no warnings for good dir (init.lua skipped)')

local b = L.load 'tests/fixtures/lang_broken'
H.eq(b.parsers, { 'g' }, 'good file still loads beside broken ones')
H.eq(#H.warnings, 2, 'one warning per broken file')
H.ok(L.had_errors == true, 'had_errors set after a broken lang file')

local e = L.load 'tests/fixtures/lang_empty'
H.eq(e, { servers = {}, tools = {}, formatters = {}, linters = {}, parsers = {}, plugins = {} }, 'empty dir')

-- A file with the wrong shape is skipped as a whole and does not stop the others
H.warnings = {}
local ok_bad, bad = pcall(L.load, 'tests/fixtures/lang_badshape')
H.ok(ok_bad, 'wrong-shaped file does not throw: ' .. tostring(bad))
if ok_bad then
  H.eq(bad.parsers, { 'z' }, 'only the good file merged (no half-merged x)')
  H.eq(#bad.plugins, 0, 'plugin without src skipped')
end
H.eq(#H.warnings, 2, 'one warning per wrong-shaped file')

H.restore_notify()
H.finish()
