-- Lua (Neovim config and plugins)

return {
  servers = {
    stylua = {}, -- Used to format Lua code

    lua_ls = {
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false -- formatting is done by stylua
      end,
      ---@type lspconfig.settings.lua_ls
      settings = {
        Lua = {
          format = { enable = false }, -- formatting is done by stylua
          workspace = { checkThirdParty = false },
        },
      },
    },
  },
  parsers = { 'lua', 'luadoc' },
  plugins = {
    {
      -- Tells lua_ls about Neovim's API and only the plugins a file actually `require`s.
      -- Much faster than indexing every plugin on the runtime path.
      src = 'https://github.com/folke/lazydev.nvim',
      ft = 'lua',
      setup = function()
        require('lazydev').setup {
          library = {
            { path = '${3rd}/luv/library', words = { 'vim%.uv' } }, -- types for vim.uv
          },
        }
      end,
    },
  },
}
