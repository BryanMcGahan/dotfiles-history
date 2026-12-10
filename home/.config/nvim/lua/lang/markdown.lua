-- Markdown

return {
  servers = { marksman = {} },
  tools = { 'prettier', 'markdownlint' },
  formatters = { markdown = { 'prettier' } },
  linters = { markdown = { 'markdownlint' } },
  parsers = { 'markdown', 'markdown_inline' },
  plugins = {
    {
      -- Renders headings, lists, code blocks and tables in the buffer
      src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim',
      ft = 'markdown',
      setup = function() require('render-markdown').setup {} end,
    },
  },
}
