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

-- Keymaps below follow LazyVim. See https://www.lazyvim.org/keymaps
local pick = Snacks.picker
local map = vim.keymap.set

--- Project root for the current buffer, like LazyVim's: the LSP root, else the git root, else the cwd.
--- Keys with a lowercase letter search the root; the uppercase version searches the cwd.
local function root()
  local path = vim.api.nvim_buf_get_name(0)
  for _, client in ipairs(vim.lsp.get_clients { bufnr = 0 }) do
    local dir = client.config.root_dir
    if dir and path ~= '' and vim.startswith(path, dir) then return dir end
  end
  return vim.fs.root(0, '.git') or vim.uv.cwd()
end

-- Buffers: close without closing the window (snacks' bufdelete keeps your layout)
map('n', '<leader>bd', function() Snacks.bufdelete() end, { desc = 'Delete Buffer' })
map('n', '<leader>bo', function() Snacks.bufdelete.other() end, { desc = 'Delete Other Buffers' })

-- Terminal: CTRL+/ toggles a terminal at the bottom (some terminals send CTRL+_ for it).
-- In the terminal, press <Esc> twice for normal mode.
for _, key in ipairs { '<C-/>', '<C-_>' } do
  map({ 'n', 't' }, key, function() Snacks.terminal.toggle(nil, { cwd = root() }) end, { desc = 'Terminal (Root Dir)' })
end
map('n', '<leader>ft', function() Snacks.terminal(nil, { cwd = root() }) end, { desc = 'Terminal (Root Dir)' })
map('n', '<leader>fT', function() Snacks.terminal() end, { desc = 'Terminal (cwd)' })

-- Top-level pickers
map('n', '<leader><space>', function() pick.files { cwd = root() } end, { desc = 'Find Files (Root Dir)' })
map('n', '<leader>,', function() pick.buffers() end, { desc = 'Buffers' })
map('n', '<leader>/', function() pick.grep { cwd = root() } end, { desc = 'Grep (Root Dir)' })
map('n', '<leader>:', function() pick.command_history() end, { desc = 'Command History' })

-- <leader>f: find
map('n', '<leader>fb', function() pick.buffers() end, { desc = 'Buffers' })
map('n', '<leader>fB', function() pick.buffers { hidden = true, nofile = true } end, { desc = 'Buffers (all)' })
map('n', '<leader>fc', function() pick.files { cwd = vim.fn.stdpath 'config', follow = true } end, { desc = 'Find Config File' })
map('n', '<leader>ff', function() pick.files { cwd = root() } end, { desc = 'Find Files (Root Dir)' })
map('n', '<leader>fF', function() pick.files() end, { desc = 'Find Files (cwd)' })
map('n', '<leader>fg', function() pick.git_files() end, { desc = 'Find Files (git-files)' })
map('n', '<leader>fr', function() pick.recent() end, { desc = 'Recent' })
map('n', '<leader>fR', function() pick.recent { filter = { cwd = true } } end, { desc = 'Recent (cwd)' })
map('n', '<leader>fp', function() pick.projects() end, { desc = 'Projects' })

-- <leader>s: search
map('n', '<leader>s"', function() pick.registers() end, { desc = 'Registers' })
map('n', '<leader>s/', function() pick.search_history() end, { desc = 'Search History' })
map('n', '<leader>sa', function() pick.autocmds() end, { desc = 'Autocmds' })
map('n', '<leader>sb', function() pick.lines() end, { desc = 'Buffer Lines' })
map('n', '<leader>sB', function() pick.grep_buffers() end, { desc = 'Grep Open Buffers' })
map('n', '<leader>sc', function() pick.command_history() end, { desc = 'Command History' })
map('n', '<leader>sC', function() pick.commands() end, { desc = 'Commands' })
map('n', '<leader>sd', function() pick.diagnostics() end, { desc = 'Diagnostics' })
map('n', '<leader>sD', function() pick.diagnostics_buffer() end, { desc = 'Buffer Diagnostics' })
map('n', '<leader>sg', function() pick.grep { cwd = root() } end, { desc = 'Grep (Root Dir)' })
map('n', '<leader>sG', function() pick.grep() end, { desc = 'Grep (cwd)' })
map('n', '<leader>sh', function() pick.help() end, { desc = 'Help Pages' })
map('n', '<leader>sH', function() pick.highlights() end, { desc = 'Highlights' })
map('n', '<leader>si', function() pick.icons() end, { desc = 'Icons' })
map('n', '<leader>sj', function() pick.jumps() end, { desc = 'Jumps' })
map('n', '<leader>sk', function() pick.keymaps() end, { desc = 'Keymaps' })
map('n', '<leader>sl', function() pick.loclist() end, { desc = 'Location List' })
map('n', '<leader>sm', function() pick.marks() end, { desc = 'Marks' })
map('n', '<leader>sM', function() pick.man() end, { desc = 'Man Pages' })
map('n', '<leader>sq', function() pick.qflist() end, { desc = 'Quickfix List' })
map('n', '<leader>sR', function() pick.resume() end, { desc = 'Resume' })
map('n', '<leader>su', function() pick.undo() end, { desc = 'Undotree' })
map({ 'n', 'x' }, '<leader>sw', function() pick.grep_word { cwd = root() } end, { desc = 'Visual selection or word (Root Dir)' })
map({ 'n', 'x' }, '<leader>sW', function() pick.grep_word() end, { desc = 'Visual selection or word (cwd)' })
map('n', '<leader>ss', function() pick.lsp_symbols() end, { desc = 'LSP Symbols' })
map('n', '<leader>sS', function() pick.lsp_workspace_symbols() end, { desc = 'LSP Workspace Symbols' })
map('n', '<leader>uC', function() pick.colorschemes() end, { desc = 'Colorschemes' })

-- <leader>g: git
map('n', '<leader>gg', function() Snacks.lazygit { cwd = root() } end, { desc = 'Lazygit (Root Dir)' })
map('n', '<leader>gG', function() Snacks.lazygit() end, { desc = 'Lazygit (cwd)' })
map('n', '<leader>gb', function() pick.git_log_line() end, { desc = 'Git Blame Line' })
map('n', '<leader>gf', function() pick.git_log_file() end, { desc = 'Git Current File History' })
map('n', '<leader>gl', function() pick.git_log { cwd = root() } end, { desc = 'Git Log' })
map('n', '<leader>gL', function() pick.git_log() end, { desc = 'Git Log (cwd)' })
map('n', '<leader>gd', function() pick.git_diff() end, { desc = 'Git Diff (hunks)' })
map('n', '<leader>gs', function() pick.git_status() end, { desc = 'Git Status' })
map('n', '<leader>gS', function() pick.git_stash() end, { desc = 'Git Stash' })
map({ 'n', 'x' }, '<leader>gB', function() Snacks.gitbrowse() end, { desc = 'Git Browse (open)' })
map({ 'n', 'x' }, '<leader>gY', function()
  Snacks.gitbrowse {
    open = function(url) vim.fn.setreg('+', url) end,
    notify = false,
  }
end, { desc = 'Git Browse (copy)' })

-- <leader>c: code. LSP rename / code actions are in lua/plugins/lsp.lua
map('n', '<leader>cR', function() Snacks.rename.rename_file() end, { desc = 'Rename File' })

-- LSP pickers, added when an LSP attaches to a buffer
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('snacks-picker-lsp-attach', { clear = true }),
  callback = function(event)
    local function bmap(lhs, fn, desc, opts) map('n', lhs, fn, vim.tbl_extend('force', { buffer = event.buf, desc = desc }, opts or {})) end
    bmap('gd', function() pick.lsp_definitions() end, 'Goto Definition') -- jump back with <C-o>
    bmap('gD', function() pick.lsp_declarations() end, 'Goto Declaration')
    -- nowait: don't wait to see if you're typing one of Neovim's built-in gr* keys
    bmap('gr', function() pick.lsp_references() end, 'References', { nowait = true })
    bmap('gI', function() pick.lsp_implementations() end, 'Goto Implementation')
    bmap('gy', function() pick.lsp_type_definitions() end, 'Goto T[y]pe Definition')
    bmap('gai', function() pick.lsp_incoming_calls() end, 'C[a]lls Incoming')
    bmap('gao', function() pick.lsp_outgoing_calls() end, 'C[a]lls Outgoing')
    -- Jump between highlighted references (set per buffer so filetype ]] / [[ maps don't win)
    bmap(']]', function() Snacks.words.jump(vim.v.count1) end, 'Next Reference')
    bmap('[[', function() Snacks.words.jump(-vim.v.count1) end, 'Prev Reference')
    bmap('<A-n>', function() Snacks.words.jump(vim.v.count1, true) end, 'Next Reference')
    bmap('<A-p>', function() Snacks.words.jump(-vim.v.count1, true) end, 'Prev Reference')
  end,
})

-- Explorer: <leader>e / <leader>fe toggle it at the project root, <leader>E / <leader>fE at the cwd.
-- \ toggles it with the current file revealed.
local function explorer_toggle(opts)
  local open = pick.get { source = 'explorer' }
  if #open > 0 then
    for _, p in ipairs(open) do
      p:close()
    end
  elseif opts.reveal then
    Snacks.explorer.reveal()
  else
    Snacks.explorer { cwd = opts.cwd }
  end
end
map('n', '<leader>e', function() explorer_toggle { cwd = root() } end, { desc = 'Explorer Snacks (root dir)' })
map('n', '<leader>fe', function() explorer_toggle { cwd = root() } end, { desc = 'Explorer Snacks (root dir)' })
map('n', '<leader>E', function() explorer_toggle { cwd = vim.uv.cwd() } end, { desc = 'Explorer Snacks (cwd)' })
map('n', '<leader>fE', function() explorer_toggle { cwd = vim.uv.cwd() } end, { desc = 'Explorer Snacks (cwd)' })
map('n', '\\', function() explorer_toggle { reveal = true } end, { desc = 'Explorer reveal current file' })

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

-- <leader>u: UI toggles. which-key shows whether each one is on or off.
local toggle = Snacks.toggle
toggle.option('spell', { name = 'Spelling' }):map '<leader>us'
toggle.option('wrap', { name = 'Wrap' }):map '<leader>uw'
toggle.option('relativenumber', { name = 'Relative Number' }):map '<leader>uL'
toggle.line_number():map '<leader>ul'
toggle.diagnostics():map '<leader>ud'
toggle.option('conceallevel', { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2, name = 'Conceal Level' }):map '<leader>uc'
toggle.option('showtabline', { off = 0, on = vim.o.showtabline > 0 and vim.o.showtabline or 2, name = 'Tabline' }):map '<leader>uA'
toggle.option('background', { off = 'light', on = 'dark', name = 'Dark Background' }):map '<leader>ub'
toggle.treesitter():map '<leader>uT'
toggle.inlay_hints():map '<leader>uh'
toggle.zen():map '<leader>uz'
toggle.zoom():map('<leader>uZ'):map '<leader>wm'
toggle
  .new({
    id = 'indent_guides',
    name = 'Indent Guides',
    get = function() return require('ibl.config').get_config(0).enabled end,
    set = function(state) require('ibl').update { enabled = state } end,
  })
  :map '<leader>ug'
toggle
  .new({
    id = 'git_signs',
    name = 'Git Signs',
    get = function() return require('gitsigns.config').config.signcolumn end,
    set = function(state) require('gitsigns').toggle_signs(state) end,
  })
  :map '<leader>uG'
-- Format on save: <leader>uf for every buffer, <leader>uF for this one (see lua/plugins/conform.lua)
toggle
  .new({
    id = 'autoformat',
    name = 'Auto Format (Global)',
    get = function() return vim.g.autoformat == true end,
    set = function(state)
      vim.g.autoformat = state
      vim.b.autoformat = nil
    end,
  })
  :map '<leader>uf'
toggle
  .new({
    id = 'autoformat_buffer',
    name = 'Auto Format (Buffer)',
    get = function()
      if vim.b.autoformat ~= nil then return vim.b.autoformat end
      return vim.g.autoformat == true
    end,
    set = function(state) vim.b.autoformat = state end,
  })
  :map '<leader>uF'
