return {
  servers = { foo = { cmd = { 'a' } } },
  tools = { 't1' },
  formatters = { md = { 'f1' } },
  linters = { md = { 'l1' } },
  parsers = { 'p1' },
  plugins = { { src = 'https://github.com/x/plug.nvim', ft = 'md' } },
}
