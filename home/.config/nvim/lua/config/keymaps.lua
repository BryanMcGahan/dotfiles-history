-- General keymaps, following LazyVim's defaults. Plugin-specific keymaps live in that plugin's file
-- (pickers, explorer, git and <leader>u toggles are in lua/plugins/snacks.lua).
-- See `:help vim.keymap.set()` and https://www.lazyvim.org/keymaps

local map = vim.keymap.set

-- Move by screen line on wrapped text, unless a count is given (so 5j still works)
map({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { desc = 'Down', expr = true, silent = true })
map({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { desc = 'Up', expr = true, silent = true })

-- Windows: CTRL+<hjkl> to move, CTRL+<arrows> to resize. See `:help wincmd`
map('n', '<C-h>', '<C-w>h', { desc = 'Go to Left Window', remap = true })
map('n', '<C-j>', '<C-w>j', { desc = 'Go to Lower Window', remap = true })
map('n', '<C-k>', '<C-w>k', { desc = 'Go to Upper Window', remap = true })
map('n', '<C-l>', '<C-w>l', { desc = 'Go to Right Window', remap = true })
map('n', '<C-Up>', '<cmd>resize +2<cr>', { desc = 'Increase Window Height' })
map('n', '<C-Down>', '<cmd>resize -2<cr>', { desc = 'Decrease Window Height' })
map('n', '<C-Left>', '<cmd>vertical resize -2<cr>', { desc = 'Decrease Window Width' })
map('n', '<C-Right>', '<cmd>vertical resize +2<cr>', { desc = 'Increase Window Width' })
map('n', '<leader>w', '<C-w>', { desc = 'Windows', remap = true })
map('n', '<leader>-', '<C-w>s', { desc = 'Split Window Below', remap = true })
map('n', '<leader>|', '<C-w>v', { desc = 'Split Window Right', remap = true })
map('n', '<leader>wd', '<C-w>c', { desc = 'Delete Window', remap = true })

-- Move lines up/down with ALT+j / ALT+k
map('n', '<A-j>', "<cmd>execute 'move .+' . v:count1<cr>==", { desc = 'Move Down' })
map('n', '<A-k>', "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = 'Move Up' })
map('i', '<A-j>', '<esc><cmd>m .+1<cr>==gi', { desc = 'Move Down' })
map('i', '<A-k>', '<esc><cmd>m .-2<cr>==gi', { desc = 'Move Up' })
map('v', '<A-j>', ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = 'Move Down' })
map('v', '<A-k>', ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = 'Move Up' })

-- Buffers (shown as tabs in the tab bar). <leader>bd / <leader>bo are in lua/plugins/snacks.lua
map('n', '<S-h>', '<cmd>bprevious<cr>', { desc = 'Prev Buffer' })
map('n', '<S-l>', '<cmd>bnext<cr>', { desc = 'Next Buffer' })
map('n', '<leader>bb', '<cmd>e #<cr>', { desc = 'Switch to Other Buffer' })
map('n', '<leader>`', '<cmd>e #<cr>', { desc = 'Switch to Other Buffer' })
map('n', '<leader>bD', '<cmd>bd<cr>', { desc = 'Delete Buffer and Window' })

-- Clear search highlight with <Esc>; <leader>ur also redraws the screen
map({ 'i', 'n', 's' }, '<esc>', function()
  vim.cmd 'noh'
  return '<esc>'
end, { expr = true, desc = 'Escape and Clear hlsearch' })
map('n', '<leader>ur', '<cmd>nohlsearch<bar>diffupdate<bar>normal! <C-L><cr>', { desc = 'Redraw / Clear hlsearch / Diff Update' })

-- n / N always search forward / backward, whichever way the search started, and center the match
map('n', 'n', "'Nn'[v:searchforward].'zv'", { expr = true, desc = 'Next Search Result' })
map({ 'x', 'o' }, 'n', "'Nn'[v:searchforward]", { expr = true, desc = 'Next Search Result' })
map('n', 'N', "'nN'[v:searchforward].'zv'", { expr = true, desc = 'Prev Search Result' })
map({ 'x', 'o' }, 'N', "'nN'[v:searchforward]", { expr = true, desc = 'Prev Search Result' })

-- Undo break-points, so u doesn't undo a whole paragraph of typing
for _, ch in ipairs { ',', '.', ';' } do
  map('i', ch, ch .. '<c-g>u')
end

-- Save with CTRL+s
map({ 'i', 'x', 'n', 's' }, '<C-s>', '<cmd>w<cr><esc>', { desc = 'Save File' })

-- Look up the word under the cursor with 'keywordprg' (man pages, :help, ...)
map('n', '<leader>K', '<cmd>norm! K<cr>', { desc = 'Keywordprg' })

-- Keep the selection after indenting
map('x', '<', '<gv', { desc = 'Indent left' })
map('x', '>', '>gv', { desc = 'Indent right' })

-- Add a comment line below / above
map('n', 'gco', 'o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>', { desc = 'Add Comment Below' })
map('n', 'gcO', 'O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>', { desc = 'Add Comment Above' })

-- New file
map('n', '<leader>fn', '<cmd>enew<cr>', { desc = 'New File' })

-- Location / quickfix lists
local function toggle_list(is_open, open, close)
  local ok, err = pcall(is_open() and close or open)
  if not ok and err then vim.notify(err, vim.log.levels.ERROR) end
end
map('n', '<leader>xl', function() toggle_list(function() return vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 end, vim.cmd.lopen, vim.cmd.lclose) end, { desc = 'Location List' })
map('n', '<leader>xq', function() toggle_list(function() return vim.fn.getqflist({ winid = 0 }).winid ~= 0 end, vim.cmd.copen, vim.cmd.cclose) end, { desc = 'Quickfix List' })

-- Diagnostics. ]d / [d (any severity) are Neovim defaults
local function diagnostic_goto(next, severity)
  return function() vim.diagnostic.jump { count = (next and 1 or -1) * vim.v.count1, severity = severity and vim.diagnostic.severity[severity] or nil, float = true } end
end
map('n', '<leader>cd', vim.diagnostic.open_float, { desc = 'Line Diagnostics' })
map('n', ']e', diagnostic_goto(true, 'ERROR'), { desc = 'Next Error' })
map('n', '[e', diagnostic_goto(false, 'ERROR'), { desc = 'Prev Error' })
map('n', ']w', diagnostic_goto(true, 'WARN'), { desc = 'Next Warning' })
map('n', '[w', diagnostic_goto(false, 'WARN'), { desc = 'Prev Warning' })

-- Quit
map('n', '<leader>qq', '<cmd>qa<cr>', { desc = 'Quit All' })

-- Inspect highlights / treesitter under the cursor
map('n', '<leader>ui', vim.show_pos, { desc = 'Inspect Pos' })
map('n', '<leader>uI', function()
  vim.treesitter.inspect_tree()
  vim.api.nvim_input 'I'
end, { desc = 'Inspect Tree' })

-- Tabs
map('n', '<leader><tab>l', '<cmd>tablast<cr>', { desc = 'Last Tab' })
map('n', '<leader><tab>o', '<cmd>tabonly<cr>', { desc = 'Close Other Tabs' })
map('n', '<leader><tab>f', '<cmd>tabfirst<cr>', { desc = 'First Tab' })
map('n', '<leader><tab><tab>', '<cmd>tabnew<cr>', { desc = 'New Tab' })
map('n', '<leader><tab>]', '<cmd>tabnext<cr>', { desc = 'Next Tab' })
map('n', '<leader><tab>d', '<cmd>tabclose<cr>', { desc = 'Close Tab' })
map('n', '<leader><tab>[', '<cmd>tabprevious<cr>', { desc = 'Previous Tab' })
