-- General autocommands. See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text. See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- Keep empty, unnamed buffers (the "[No Name]" ones) out of the tab bar and buffer list.
-- They show up as soon as you type something in them.
local function update_listed(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= '' or vim.api.nvim_buf_get_name(buf) ~= '' then return end
  local blank = not vim.bo[buf].modified and vim.api.nvim_buf_line_count(buf) == 1 and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ''
  vim.bo[buf].buflisted = not blank
end

vim.api.nvim_create_autocmd({ 'BufAdd', 'BufEnter', 'TextChanged', 'TextChangedI' }, {
  desc = 'Hide empty unnamed buffers from the tab bar',
  group = vim.api.nvim_create_augroup('hide-blank-buffers', { clear = true }),
  callback = function(ev) update_listed(ev.buf) end,
})
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  update_listed(buf) -- the buffer Neovim starts with
end
