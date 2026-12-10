-- Neovim config entry point.
--
--   lua/config/   core settings: options, keymaps, autocmds, plugin-manager helpers
--   lua/plugins/  one file per plugin, loaded automatically in alphabetical order
--   lua/lang/     one file per language: servers, formatters, linters, parsers, plugins
--
-- Run `:checkhealth config` if something seems broken.

-- Faster startup by caching compiled Lua modules
vim.loader.enable()

require 'config.options'
require 'config.keymaps'
require 'config.autocmds'
require 'config.pack'

-- Plugins: every file in lua/plugins/ loads automatically (see lua/plugins/init.lua)
local plugins = require 'plugins'
plugins.load()

-- Language-only plugins from lua/lang, loaded on first use of their filetype
require('lang').setup_plugins()

-- After startup, offer to delete plugins whose file was removed
vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = function()
    if #vim.api.nvim_list_uis() > 0 then vim.schedule(plugins.clean_unused) end
  end,
})

-- vim: ts=2 sts=2 sw=2 et
