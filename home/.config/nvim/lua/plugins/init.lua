-- Plugin loader.
--
-- Every `.lua` file in this folder is one plugin and is loaded automatically,
-- in alphabetical order. To add a plugin, add a file; restart and vim.pack offers to install it.
--
--   Turn a plugin off without deleting it:  rename `name.lua` to `name.lua.off`
--   Load a file before the others:           give it a leading number, e.g. `00-colors.lua`
--   Remove a plugin:                         delete its file; on the next start you're asked
--                                            whether to delete plugins no file uses anymore

local M = {}

--- True if any plugin file failed to load this session (cleanup is skipped then).
M.had_errors = false

--- Load every plugin file in `dir` (default: this folder) as `<prefix>.<name>`.
---@param dir? string
---@param prefix? string module prefix, default 'plugins'
function M.load(dir, prefix)
  dir = dir or vim.fs.joinpath(vim.fn.stdpath 'config', 'lua', 'plugins')
  prefix = prefix or 'plugins'

  local files = {}
  for name, type in vim.fs.dir(dir) do
    if (type == 'file' or type == 'link') and name:match '%.lua$' and name ~= 'init.lua' then table.insert(files, name) end
  end
  table.sort(files)

  for _, name in ipairs(files) do
    local module = prefix .. '.' .. name:gsub('%.lua$', '')
    local ok, err = pcall(require, module)
    if not ok then
      M.had_errors = true
      vim.notify(('plugins/%s failed to load:\n%s'):format(name, err), vim.log.levels.ERROR)
    end
  end
end

--- Plugins on disk that no file added this session.
---@return string[]
function M.unused()
  local names = {}
  for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
    if not plugin.active then table.insert(names, plugin.spec.name) end
  end
  table.sort(names)
  return names
end

--- Ask to delete unused plugins. Skipped if a plugin or language file failed to load,
--- since its plugins would wrongly look unused.
function M.clean_unused()
  local lang = package.loaded['lang']
  if M.had_errors or (lang and lang.had_errors) then return end

  local names = M.unused()
  if #names == 0 then return end

  local msg = 'Remove plugins no file uses anymore?\n\n  ' .. table.concat(names, '\n  ')
  if vim.fn.confirm(msg, '&Yes\n&No', 2) == 1 then
    vim.pack.del(names)
    vim.notify('Removed: ' .. table.concat(names, ', '))
  end
end

return M
