-- Empty unnamed buffers never show as a tab; closing the last file opens the dashboard
local H = dofile 'tests/helpers.lua'
vim.opt.rtp:prepend(H.root)
vim.cmd.source(H.root .. '/init.lua')
vim.cmd 'filetype plugin indent on'

local function listed_names()
  local l = {}
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[b].buflisted then
      local n = vim.api.nvim_buf_get_name(b)
      table.insert(l, n == '' and '[No Name]' or vim.fn.fnamemodify(n, ':t'))
    end
  end
  return l
end

local opened = 0
Snacks.dashboard.open = function() opened = opened + 1 end -- the real one skips headless sessions

H.eq(listed_names(), {}, 'startup buffer is not a tab')

vim.cmd.edit 'README.md'
vim.cmd.enew()
H.eq(listed_names(), { 'README.md' }, 'new empty buffer is not a tab')
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'hello' })
vim.api.nvim_exec_autocmds('TextChanged', { buffer = 0 })
H.eq(listed_names(), { 'README.md', '[No Name]' }, 'it becomes a tab once it has text')
vim.cmd 'bdelete!'

vim.cmd.edit 'README.md'
vim.cmd 'bdelete'
vim.wait(100, function() return opened > 0 end)
H.eq(listed_names(), {}, 'closing the last file leaves no tab')
H.eq(opened, 1, 'closing the last file opens the dashboard')
H.finish()
