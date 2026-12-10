-- Expected keymaps exist and every keymap has a description (so which-key shows it)
local H = dofile 'tests/helpers.lua'
vim.opt.rtp:prepend(H.root)
vim.cmd.source(H.root .. '/init.lua')

local function desc(mode, lhs) return vim.fn.maparg(lhs:gsub('<leader>', ' '), mode, false, true).desc end

-- LazyVim layout (see lua/config/keymaps.lua and lua/plugins/snacks.lua)
local expected = {
  { 'n', '<Esc>' }, { 'n', '<C-s>' }, { 'n', '<leader>qq' },
  -- buffers
  { 'n', '<S-h>' }, { 'n', '<S-l>' }, { 'n', '<leader>bd' }, { 'n', '<leader>bo' }, { 'n', '<leader>bb' }, { 'n', '<leader>bD' },
  -- indent
  { 'x', '<' }, { 'x', '>' },
  -- windows
  { 'n', '<leader>-' }, { 'n', '<leader>|' }, { 'n', '<leader>wd' }, { 'n', '<leader>wm' },
  -- terminal
  { 'n', '<C-/>' }, { 't', '<C-/>' }, { 'n', '<leader>ft' },
  -- find / search
  { 'n', '<leader><space>' }, { 'n', '<leader>,' }, { 'n', '<leader>/' }, { 'n', '<leader>ff' }, { 'n', '<leader>fr' }, { 'n', '<leader>fc' },
  { 'n', '<leader>sg' }, { 'n', '<leader>sh' }, { 'n', '<leader>sk' }, { 'n', '<leader>sR' }, { 'x', '<leader>sw' }, { 'n', '<leader>ss' },
  -- explorer
  { 'n', '<leader>e' }, { 'n', '<leader>E' }, { 'n', '\\' },
  -- code / diagnostics / quickfix
  { 'n', '<leader>cd' }, { 'n', '<leader>cf' }, { 'x', '<leader>cf' }, { 'n', '<leader>cR' }, { 'n', ']e' }, { 'n', '[w' },
  { 'n', '<leader>xl' }, { 'n', '<leader>xq' },
  -- todo
  { 'n', ']t' }, { 'n', '[t' }, { 'n', '<leader>st' }, { 'n', '<leader>sT' },
  -- git
  { 'n', '<leader>gg' }, { 'n', '<leader>gb' }, { 'n', '<leader>gB' }, { 'n', '<leader>gs' },
  -- toggles
  { 'n', '<leader>ud' }, { 'n', '<leader>uL' }, { 'n', '<leader>us' }, { 'n', '<leader>uf' }, { 'n', '<leader>uh' }, { 'n', '<leader>ug' },
  -- tabs
  { 'n', '<leader><tab><tab>' },
  -- which-key
  { 'n', '<leader>?' },
}
for _, e in ipairs(expected) do
  local d = desc(e[1], e[2])
  H.ok(d and d ~= '', ('%s %s has a description'):format(e[1], e[2]))
end

-- Kickstart keys that were replaced are gone
for _, lhs in ipairs { '<leader>sf', '<leader>sr', '<leader>s.', '<leader>sn', '<leader>td', '<leader>tn', '<leader>ts', '<leader>f', '<leader>q' } do
  H.ok(vim.fn.maparg(lhs:gsub('<leader>', ' '), 'n') == '', 'kickstart key removed: ' .. lhs)
end

-- which-key groups for every prefix
local groups = {}
for _, s in ipairs(require('which-key.config').options.spec or {}) do
  if s.group then groups[s[1]] = s.group end
end
for _, g in ipairs { '<leader><tab>', '<leader>b', '<leader>c', '<leader>f', '<leader>g', '<leader>gh', '<leader>q', '<leader>s', '<leader>u', '<leader>w', '<leader>x', 'gs' } do
  H.ok(groups[g] ~= nil, 'which-key group for ' .. g)
end
H.finish()
