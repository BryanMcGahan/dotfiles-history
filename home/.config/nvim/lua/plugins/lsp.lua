-- LSP: keymaps, server configuration, and Mason installs.
--  See `:help lsp-config` and `:help lsp-vs-treesitter`

local gh = require('config.pack').gh

--  This function gets run when an LSP attaches to a particular buffer.
--    That is to say, every time a new file is opened that is associated with
--    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
--    function will be executed to configure the current buffer
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    -- NOTE: Remember that Lua is a real programming language, and as such it is possible
    -- to define small helper and utility functions so you don't have to repeat yourself.
    --
    -- In this case, we create a function that lets us more easily define mappings specific
    -- for LSP related items. It sets the mode, buffer and description for us each time.
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    -- LazyVim's LSP keys. gd / gr / gI / gy / gD and the symbol pickers are in lua/plugins/snacks.lua.
    -- K (hover) is a Neovim default.
    map('gK', vim.lsp.buf.signature_help, 'Signature Help')
    map('<C-k>', vim.lsp.buf.signature_help, 'Signature Help', 'i')
    map('<leader>ca', vim.lsp.buf.code_action, 'Code Action', { 'n', 'x' })
    map('<leader>cA', function() vim.lsp.buf.code_action { apply = true, context = { only = { 'source' }, diagnostics = {} } } end, 'Source Action')
    map('<leader>cr', vim.lsp.buf.rename, 'Rename')
    map('<leader>cc', vim.lsp.codelens.run, 'Run Codelens', { 'n', 'x' })
    map('<leader>cC', function() vim.lsp.codelens.refresh { bufnr = event.buf } end, 'Refresh & Display Codelens')
    map('<leader>cl', '<cmd>checkhealth vim.lsp<cr>', 'Lsp Info')

    -- Highlighting references of the word under the cursor is done by snacks words (lua/plugins/snacks.lua).
    -- Inlay hints are toggled with <leader>uh (also in lua/plugins/snacks.lua).
  end,
})

-- Language servers come from `lua/lang/*.lua` (see `lua/lang/init.lua`).
-- They are installed by Mason and enabled below. See `:help lsp-config`
local lang = require('lang').load()
local servers = lang.servers

vim.pack.add {
  gh 'neovim/nvim-lspconfig',
  gh 'mason-org/mason.nvim',
  gh 'mason-org/mason-lspconfig.nvim',
  gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
}

-- Automatically install LSPs and related tools to stdpath for Neovim
require('mason').setup {}

-- Translates between nvim-lspconfig server names and mason.nvim package names (e.g. lua_ls <-> lua-language-server)
require('mason-lspconfig').setup {
  automatic_enable = false, -- Change this to true if you want to automatically enable servers that are installed manually (e.g. via :Mason / :MasonInstall)
}

-- Ensure the servers and tools above are installed
--
-- To check the current status of installed tools and/or manually install
-- other tools, you can run
--    :Mason
--
-- You can press `g?` for help in this menu.
local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, lang.tools) -- formatters, linters, etc. from lua/lang

require('mason-tool-installer').setup { ensure_installed = ensure_installed }

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end
