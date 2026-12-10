-- Formatting with conform.nvim

local gh = require('config.pack').gh

vim.pack.add { gh 'stevearc/conform.nvim' }
require('conform').setup {
  notify_on_error = false,
  -- Format on save is off by default. Turn it on with <leader>uf (all buffers) or <leader>uF (this buffer),
  -- or set `vim.g.autoformat = true` in lua/config/options.lua to start with it on, as LazyVim does.
  format_on_save = function(bufnr)
    local enabled = vim.b[bufnr].autoformat
    if enabled == nil then enabled = vim.g.autoformat end
    if enabled then return { timeout_ms = 500 } end
  end,
  default_format_opts = {
    lsp_format = 'fallback', -- Use external formatters if configured below, otherwise use LSP formatting. Set to `false` to disable LSP formatting entirely.
  },
  -- Formatters per filetype come from `lua/lang/*.lua`. Without one, LSP formatting is used.
  formatters_by_ft = require('lang').load().formatters,
}

vim.keymap.set({ 'n', 'x' }, '<leader>cf', function() require('conform').format { async = true } end, { desc = 'Format' })
vim.keymap.set({ 'n', 'x' }, '<leader>cF', function() require('conform').format { formatters = { 'injected' }, timeout_ms = 3000 } end, { desc = 'Format Injected Langs' })
