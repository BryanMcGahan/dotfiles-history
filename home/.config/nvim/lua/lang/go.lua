-- Go

return {
  servers = {
    gopls = {
      settings = {
        gopls = {
          gofumpt = true, -- format with gofumpt's stricter rules when gopls formats
          staticcheck = true, -- extra lint checks, shown as diagnostics
          usePlaceholders = true, -- fill in function arguments on completion
          completeUnimported = true,
          analyses = { unusedparams = true, unusedwrite = true, nilness = true, shadow = true },
          hints = {
            assignVariableTypes = true,
            compositeLiteralFields = true,
            constantValues = true,
            functionTypeParameters = true,
            parameterNames = true,
            rangeVariableTypes = true,
          },
        },
      },
    },
  },
  tools = { 'goimports', 'gofumpt' },
  -- goimports fixes imports, then gofumpt formats
  formatters = { go = { 'goimports', 'gofumpt' } },
  parsers = { 'go', 'gomod', 'gosum', 'gowork' },
}
