-- Expected keymaps exist and every keymap has a description (so which-key shows it)
local H = dofile 'tests/helpers.lua'
vim.opt.rtp:prepend(H.root)
vim.cmd.source(H.root .. '/init.lua')

local function desc(mode, lhs) return vim.fn.maparg(lhs:gsub('<leader>', ' '), mode, false, true).desc end

local expected = {
  { 'n', '<Esc>' },
  -- buffers
  { 'n', '<leader>bd' }, { 'n', '<leader>bo' }, { 'n', '<leader>bb' },
  -- indent
  { 'x', '<' }, { 'x', '>' },
  -- windows
  { 'n', '<leader>-' }, { 'n', '<leader>|' }, { 'n', '<leader>wd' },
  -- terminal
  { 'n', '<C-/>' }, { 't', '<C-/>' },
  -- code / diagnostics
  { 'n', '<leader>cd' }, { 'n', ']t' }, { 'n', '[t' }, { 'n', '<leader>st' },
  -- toggles
  { 'n', '<leader>td' }, { 'n', '<leader>tn' }, { 'n', '<leader>ts' },
  -- which-key
  { 'n', '<leader>?' },
  -- snacks: picker, explorer, git, rename
  { 'n', '<leader>sf' }, { 'n', '<leader>sg' }, { 'n', '<leader>e' }, { 'n', '\\' },
  { 'n', '<leader>gg' }, { 'n', '<leader>gb' }, { 'n', '<leader>cR' },
}
for _, e in ipairs(expected) do
  local d = desc(e[1], e[2])
  H.ok(d and d ~= '', ('%s %s has a description'):format(e[1], e[2]))
end

-- which-key groups for every prefix
local groups = {}
for _, s in ipairs(require('which-key.config').options.spec or {}) do
  if s.group then groups[s[1]] = s.group end
end
for _, g in ipairs { '<leader>b', '<leader>c', '<leader>s', '<leader>t', '<leader>h', '<leader>w', '<leader>g', 's', 'gr' } do
  H.ok(groups[g] ~= nil, 'which-key group for ' .. g)
end
H.finish()
