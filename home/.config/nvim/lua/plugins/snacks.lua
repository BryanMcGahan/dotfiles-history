-- Dashboard shown when Neovim starts without a file. Press a key to pick an item.
-- snacks.nvim bundles many tools; only the dashboard is turned on here.
--  See `:help snacks-dashboard`

local gh = require('config.pack').gh

vim.pack.add { gh 'folke/snacks.nvim' }

-- Icons need a Nerd Font (see `vim.g.have_nerd_font` in lua/config/options.lua)
local function icon(i) return vim.g.have_nerd_font and i or '' end

require('snacks').setup {
  dashboard = {
    enabled = true,
    preset = {
      keys = {
        { icon = icon ' ', key = 'f', desc = 'Find File', action = ":lua Snacks.dashboard.pick('files')" },
        { icon = icon ' ', key = 'n', desc = 'New File', action = ':ene | startinsert' },
        { icon = icon ' ', key = 'g', desc = 'Find Text', action = ":lua Snacks.dashboard.pick('live_grep')" },
        { icon = icon ' ', key = 'r', desc = 'Recent Files', action = ":lua Snacks.dashboard.pick('oldfiles')" },
        { icon = icon ' ', key = 'c', desc = 'Config', action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
        { icon = icon ' ', key = 'm', desc = 'Mason', action = ':Mason' },
        { icon = icon ' ', key = 'u', desc = 'Update Plugins', action = ':lua vim.pack.update()' },
        { icon = icon ' ', key = 'q', desc = 'Quit', action = ':qa' },
      },
    },
    sections = {
      { section = 'header' },
      { section = 'keys', gap = 1, padding = 1 },
      { section = 'recent_files', title = 'Recent Files', indent = 2, padding = 1, limit = 5 },
    },
  },
}

-- When the last file is closed, show the dashboard instead of an empty buffer
local check_pending = false
vim.api.nvim_create_autocmd('BufDelete', {
  desc = 'Open the dashboard after closing the last file',
  group = vim.api.nvim_create_augroup('dashboard-on-last-close', { clear = true }),
  callback = function(ev)
    if not vim.bo[ev.buf].buflisted then return end -- ignore unlisted buffers, like the dashboard itself
    if check_pending then return end -- several buffers closed at once: check only once
    check_pending = true
    vim.schedule(function()
      check_pending = false
      for _, b in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[b].buflisted then return end -- other files are still open
      end
      local cur = vim.api.nvim_get_current_buf()
      if vim.bo[cur].buftype == '' and vim.api.nvim_buf_get_name(cur) == '' and not vim.bo[cur].modified then Snacks.dashboard.open() end
    end)
  end,
})

-- Buffers: close without closing the window (snacks' bufdelete keeps your layout)
vim.keymap.set('n', '<leader>bd', function() Snacks.bufdelete() end, { desc = '[B]uffer [D]elete' })
vim.keymap.set('n', '<leader>bo', function() Snacks.bufdelete.other() end, { desc = '[B]uffer delete [O]thers' })

-- Terminal: CTRL+/ toggles a terminal at the bottom (some terminals send CTRL+_ for it)
for _, key in ipairs { '<C-/>', '<C-_>' } do
  vim.keymap.set({ 'n', 't' }, key, function() Snacks.terminal.toggle() end, { desc = 'Toggle terminal' })
end
