-- Shared test helpers. Run tests from the config root: nvim --headless -u NONE -l tests/<file>.lua
local root = vim.fn.getcwd()
package.path = root .. '/lua/?.lua;' .. root .. '/lua/?/init.lua;' .. package.path

local H = { root = root, failures = 0, warnings = {} }

local orig_notify = vim.notify
function H.capture_warnings()
  vim.notify = function(msg, level)
    if level == vim.log.levels.WARN then table.insert(H.warnings, msg) end
  end
end
function H.restore_notify() vim.notify = orig_notify end

function H.eq(actual, expected, label)
  if not vim.deep_equal(actual, expected) then
    H.failures = H.failures + 1
    io.stderr:write(('FAIL %s\n  expected: %s\n  actual:   %s\n'):format(label or '', vim.inspect(expected), vim.inspect(actual)))
  end
end

function H.ok(cond, label)
  if not cond then
    H.failures = H.failures + 1
    io.stderr:write('FAIL ' .. (label or '') .. '\n')
  end
end

function H.finish()
  if H.failures > 0 then
    io.stderr:write(H.failures .. ' failure(s)\n')
    os.exit(1)
  end
  print 'OK'
  os.exit(0)
end

return H
