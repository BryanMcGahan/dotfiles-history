-- TOML

return {
  -- taplo is both the language server and the formatter (via LSP formatting fallback)
  servers = { taplo = {} },
  parsers = { 'toml' },
}
