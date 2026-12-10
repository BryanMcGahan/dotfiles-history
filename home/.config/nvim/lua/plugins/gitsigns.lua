-- Git signs in the gutter, plus hunk actions. See `:help gitsigns`

local gh = require('config.pack').gh

vim.pack.add { gh 'lewis6991/gitsigns.nvim' }
local gitsigns = require 'gitsigns'
gitsigns.setup {
  signs = {
    add = { text = '+' }, ---@diagnostic disable-line: missing-fields
    change = { text = '~' }, ---@diagnostic disable-line: missing-fields
    delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
    topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
    changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
  },
  -- LazyVim's git hunk keymaps (<leader>gh). Toggle the signs with <leader>uG (lua/plugins/snacks.lua)
  on_attach = function(bufnr)
    local function map(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true }) end

    -- Navigation (in diff mode ]c / [c still move between changes)
    map('n', ']h', function()
      if vim.wo.diff then
        vim.cmd.normal { ']c', bang = true }
      else
        gitsigns.nav_hunk 'next'
      end
    end, 'Next Hunk')
    map('n', '[h', function()
      if vim.wo.diff then
        vim.cmd.normal { '[c', bang = true }
      else
        gitsigns.nav_hunk 'prev'
      end
    end, 'Prev Hunk')
    map('n', ']H', function() gitsigns.nav_hunk 'last' end, 'Last Hunk')
    map('n', '[H', function() gitsigns.nav_hunk 'first' end, 'First Hunk')

    -- Actions. Staging a staged hunk again unstages it.
    map({ 'n', 'x' }, '<leader>ghs', ':Gitsigns stage_hunk<CR>', 'Stage Hunk')
    map({ 'n', 'x' }, '<leader>ghr', ':Gitsigns reset_hunk<CR>', 'Reset Hunk')
    map('n', '<leader>ghS', gitsigns.stage_buffer, 'Stage Buffer')
    map('n', '<leader>ghR', gitsigns.reset_buffer, 'Reset Buffer')
    map('n', '<leader>ghp', gitsigns.preview_hunk_inline, 'Preview Hunk Inline')
    map('n', '<leader>ghb', function() gitsigns.blame_line { full = true } end, 'Blame Line')
    map('n', '<leader>ghB', function() gitsigns.blame() end, 'Blame Buffer')
    map('n', '<leader>ghd', gitsigns.diffthis, 'Diff This')
    map('n', '<leader>ghD', function() gitsigns.diffthis '~' end, 'Diff This ~')

    -- Text object: ih selects the hunk under the cursor (e.g. dih, yih)
    map({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>', 'GitSigns Select Hunk')
  end,
}
