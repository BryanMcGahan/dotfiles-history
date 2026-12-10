-- Language loader.
--
-- Every other file in this folder describes one language and returns a table.
-- All fields are optional:
--
--   return {
--     servers    = { marksman = {} },                  -- LSP servers: name -> vim.lsp.Config (installed by Mason)
--     tools      = { 'prettier' },                     -- extra Mason packages (formatters, linters)
--     formatters = { markdown = { 'prettier' } },      -- conform.nvim formatters_by_ft
--     linters    = { markdown = { 'markdownlint' } },  -- nvim-lint linters_by_ft
--     parsers    = { 'markdown' },                     -- treesitter parsers
--     plugins    = {                                   -- plugins loaded on first matching FileType
--       { src = 'https://github.com/owner/repo', ft = 'markdown', setup = function() ... end },
--     },
--   }
--
-- Add a language: add a file. Remove one: delete the file.

local M = {}

---@class LangPlugin
---@field src string
---@field name? string defaults to the last part of `src`
---@field ft string|string[]
---@field setup? fun()

---@class LangMerged
---@field servers table<string, vim.lsp.Config>
---@field tools string[]
---@field formatters table<string, string[]>
---@field linters table<string, string[]>
---@field parsers string[]
---@field plugins LangPlugin[]

local cache

--- True if any language file was skipped this session (plugin cleanup is skipped then).
M.had_errors = false

--- Append items to a list, skipping ones already present.
local function append_unique(list, items)
  for _, item in ipairs(items or {}) do
    if not vim.tbl_contains(list, item) then table.insert(list, item) end
  end
end

---@param merged LangMerged
---@param spec table
local function merge(merged, spec)
  for name, config in pairs(spec.servers or {}) do
    merged.servers[name] = vim.tbl_deep_extend('force', merged.servers[name] or {}, config)
  end
  append_unique(merged.tools, spec.tools)
  append_unique(merged.parsers, spec.parsers)
  for _, key in ipairs { 'formatters', 'linters' } do
    for ft, list in pairs(spec[key] or {}) do
      merged[key][ft] = merged[key][ft] or {}
      append_unique(merged[key][ft], list)
    end
  end
  for _, plugin in ipairs(spec.plugins or {}) do
    plugin.name = plugin.name or plugin.src:match '([^/]+)$'
    table.insert(merged.plugins, plugin)
  end
end

--- Read and merge every language file in `dir`.
--- With no `dir`, reads this folder and caches the result.
---@param dir? string
---@return LangMerged
function M.load(dir)
  if not dir and cache then return cache end

  local merged = { servers = {}, tools = {}, formatters = {}, linters = {}, parsers = {}, plugins = {} }
  local path = dir or vim.fs.joinpath(vim.fn.stdpath 'config', 'lua', 'lang')

  local files = {}
  for name, type in vim.fs.dir(path) do
    if (type == 'file' or type == 'link') and name:match '%.lua$' and name ~= 'init.lua' then table.insert(files, name) end
  end
  table.sort(files) -- vim.fs.dir order is unspecified

  for _, name in ipairs(files) do
    local chunk, load_err = loadfile(vim.fs.joinpath(path, name))
    local ok, spec = false, load_err
    if chunk then
      ok, spec = pcall(chunk)
    end
    local reason
    if ok and type(spec) == 'table' then
      -- Merge into a copy so a wrongly shaped file (e.g. `tools = 'x'`) leaves nothing half-merged
      local trial = vim.deepcopy(merged)
      local merged_ok, merge_err = pcall(merge, trial, spec)
      if merged_ok then
        merged = trial
      else
        reason = tostring(merge_err)
      end
    else
      reason = ok and 'did not return a table' or tostring(spec)
    end
    if reason then
      M.had_errors = true
      vim.notify(('lang/%s skipped: %s'):format(name, reason), vim.log.levels.WARN)
    end
  end

  if not dir then cache = merged end
  return merged
end

--- Download language plugins without loading them, then load each one
--- (and run its setup) the first time a buffer of its filetype opens.
---@param plugins? LangPlugin[] defaults to `M.load().plugins`
function M.setup_plugins(plugins)
  plugins = plugins or M.load().plugins
  if #plugins == 0 then return end

  local specs = vim.tbl_map(function(p) return { src = p.src, name = p.name } end, plugins)
  vim.pack.add(specs, { load = function() end }) -- install only; loading happens below

  -- `once` is per pattern, so with a list of filetypes (or the same plugin in two files)
  -- it would load again. Track loaded plugins by name instead.
  local loaded = {}
  local group = vim.api.nvim_create_augroup('lang-plugins', { clear = true })
  for _, plugin in ipairs(plugins) do
    vim.api.nvim_create_autocmd('FileType', {
      group = group,
      pattern = plugin.ft,
      desc = 'Load ' .. plugin.name,
      callback = function()
        if loaded[plugin.name] then return true end -- returning true removes this autocmd
        loaded[plugin.name] = true
        vim.cmd.packadd(plugin.name)
        if plugin.setup then
          local ok, err = pcall(plugin.setup)
          if not ok then vim.notify(('lang: setup for %s failed: %s'):format(plugin.name, err), vim.log.levels.WARN) end
        end
      end,
    })
  end
end

return M
