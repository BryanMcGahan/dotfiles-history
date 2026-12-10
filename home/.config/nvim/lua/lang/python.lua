-- Python

return {
  servers = {
    -- Types, completion, go-to-definition, hover
    pyright = {},
    -- Linting (as diagnostics) and code actions; ruff also does the formatting below
    ruff = {
      on_init = function(client)
        client.server_capabilities.hoverProvider = false -- leave hover to pyright
      end,
    },
  },
  -- Sort imports, then format. The `ruff` Mason package provides both.
  formatters = { python = { 'ruff_organize_imports', 'ruff_format' } },
  parsers = { 'python' },
}
