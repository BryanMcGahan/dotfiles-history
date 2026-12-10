-- snacks.nvim bundles many tools. Turned on here:
--  - dashboard: shown when Neovim starts without a file. See `:help snacks-dashboard`
--  - picker: fuzzy finder for files, grep, LSP, help and more. See `:help snacks-picker`
--    In a picker, ? shows its keymaps. Snacks.picker.pickers() lists every picker.
--  - explorer: file tree (a picker in disguise, so the same keys work). See `:help snacks-explorer`
--  - bigfile: turns off heavy features (treesitter, LSP) in huge files
--  - quickfile: shows `nvim somefile` before plugins finish loading
--  - input: nicer prompt for vim.ui.input (LSP rename, etc.)
--  - words: highlights LSP references of the word under the cursor; ]] / [[ jump between them
--  - rename, lazygit, gitbrowse: used by the keymaps at the bottom of this file

local gh = require('config.pack').gh

vim.pack.add { gh 'folke/snacks.nvim' }

-- Icons need a Nerd Font (see `vim.g.have_nerd_font` in lua/config/options.lua)
local function icon(i) return vim.g.have_nerd_font and i or '' end

require('snacks').setup {
  -- Also replaces vim.ui.select (code actions, etc.) with a picker
  picker = {
    enabled = true,
    ui_select = true,
    sources = {
      explorer = { layout = { layout = { position = 'right' } } }, -- tree on the right, like neo-tree had it
    },
  },
  explorer = { enabled = true },
  bigfile = { enabled = true },
  quickfile = { enabled = true },
  input = { enabled = true },
  words = { enabled = true },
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

-- Picker keymaps. See `:help snacks-picker-sources` for every source and its options
local pick = Snacks.picker
local map = vim.keymap.set
map('n', '<leader>sh', function() pick.help() end, { desc = '[S]earch [H]elp' })
map('n', '<leader>sk', function() pick.keymaps() end, { desc = '[S]earch [K]eymaps' })
map('n', '<leader>sf', function() pick.files() end, { desc = '[S]earch [F]iles' })
map('n', '<leader>ss', function() pick.pickers() end, { desc = '[S]earch [S]elect Picker' })
map({ 'n', 'x' }, '<leader>sw', function() pick.grep_word() end, { desc = '[S]earch current [W]ord' })
map('n', '<leader>sg', function() pick.grep() end, { desc = '[S]earch by [G]rep' })
map('n', '<leader>sd', function() pick.diagnostics() end, { desc = '[S]earch [D]iagnostics' })
map('n', '<leader>sr', function() pick.resume() end, { desc = '[S]earch [R]esume' })
map('n', '<leader>s.', function() pick.recent() end, { desc = '[S]earch Recent Files ("." for repeat)' })
map('n', '<leader>sc', function() pick.commands() end, { desc = '[S]earch [C]ommands' })
map('n', '<leader><leader>', function() pick.buffers() end, { desc = '[ ] Find existing buffers' })
map('n', '<leader>/', function() pick.lines() end, { desc = '[/] Fuzzily search in current buffer' })
map('n', '<leader>s/', function() pick.grep_buffers() end, { desc = '[S]earch [/] in Open Files' })
map('n', '<leader>sn', function() pick.files { cwd = vim.fn.stdpath 'config', follow = true } end, { desc = '[S]earch [N]eovim files' })

-- LSP pickers, added when an LSP attaches to a buffer
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('snacks-picker-lsp-attach', { clear = true }),
  callback = function(event)
    local function bmap(lhs, fn, desc) map('n', lhs, fn, { buffer = event.buf, desc = desc }) end
    bmap('grr', function() pick.lsp_references() end, '[G]oto [R]eferences')
    bmap('gri', function() pick.lsp_implementations() end, '[G]oto [I]mplementation')
    bmap('grd', function() pick.lsp_definitions() end, '[G]oto [D]efinition') -- jump back with <C-o>
    bmap('grt', function() pick.lsp_type_definitions() end, '[G]oto [T]ype Definition')
    bmap('gO', function() pick.lsp_symbols() end, 'Open Document Symbols')
    bmap('gW', function() pick.lsp_workspace_symbols() end, 'Open Workspace Symbols')
    -- Jump between highlighted references (set per buffer so filetype ]] / [[ maps don't win)
    bmap(']]', function() Snacks.words.jump(vim.v.count1) end, 'Next reference')
    bmap('[[', function() Snacks.words.jump(-vim.v.count1) end, 'Previous reference')
  end,
})

-- Explorer: <leader>e toggles it, \ toggles it with the current file revealed
local function explorer_toggle(reveal)
  local open = pick.get { source = 'explorer' }
  if #open > 0 then
    for _, p in ipairs(open) do
      p:close()
    end
  elseif reveal then
    Snacks.explorer.reveal()
  else
    Snacks.explorer()
  end
end
map('n', '<leader>e', function() explorer_toggle(false) end, { desc = 'File [E]xplorer toggle' })
map('n', '\\', function() explorer_toggle(true) end, { desc = 'File explorer reveal' })

-- Close the explorer when the last other window is closed, so :q quits Neovim
vim.api.nvim_create_autocmd('QuitPre', {
  group = vim.api.nvim_create_augroup('snacks-explorer-last-window', { clear = true }),
  callback = function()
    local cur = vim.api.nvim_get_current_win()
    local snacks_wins = {}
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      local is_float = vim.api.nvim_win_get_config(win).relative ~= ''
      local is_snacks = vim.bo[vim.api.nvim_win_get_buf(win)].filetype:match '^snacks_' ~= nil
      if win ~= cur and not is_float and not is_snacks then return end -- another real window remains
      if win ~= cur and is_snacks then table.insert(snacks_wins, win) end
    end
    if #pick.get { source = 'explorer' } == 0 then return end
    -- Close the explorer's windows right now: picker:close() is deferred, and :q would
    -- run first and close your file window instead of quitting
    for _, win in ipairs(snacks_wins) do
      pcall(vim.api.nvim_win_close, win, true)
    end
  end,
})

-- Files and git
map('n', '<leader>cR', function() Snacks.rename.rename_file() end, { desc = '[C]ode [R]ename file' })
map('n', '<leader>gg', function() Snacks.lazygit() end, { desc = 'Lazy[G]it' })
map({ 'n', 'x' }, '<leader>gb', function() Snacks.gitbrowse() end, { desc = '[G]it [B]rowse (open on web)' })
