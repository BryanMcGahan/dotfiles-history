# Language modules for kickstart.nvim — design

Date: 2026-12-10 · Size: small change

## Why
Leaving LazyVim for startup speed and less bloat, while keeping its main convenience:
setting up a language in one place, the way LazyVim extras do.

## Goals
- One file per language in `lua/lang/`. Add a file to add a language, delete it to remove one.
- Startup cost close to zero for languages you aren't editing.
- Plain, readable code (about 30 to 50 lines of loader) and no new plugin manager.

## Non-goals and anti-goals
- Not porting LazyVim extras or lazy.nvim spec merging (rejected option C).
- No defaults you didn't choose. If a language file doesn't list it, it isn't installed.
- Failure even if it works: a slower startup than plain kickstart, or a loader you can't read in a minute.

## Approaches considered
- **A. Per-language files and a loader (chosen):** keeps "one place per language" with minimal code.
- B. Edit kickstart's four places by hand: fastest, but adding a language touches four spots.
- C. Switch back to lazy.nvim and reuse LazyVim extras: brings back the overhead the switch is meant to drop.

## Design
Each `lua/lang/<name>.lua` returns a table. Every field is optional:

```lua
return {
  servers    = { marksman = {} },                    -- vim.lsp.Config per server (like kickstart's `servers`)
  tools      = { 'prettier', 'markdownlint' },       -- extra Mason packages (formatters/linters)
  formatters = { markdown = { 'prettier' } },        -- conform formatters_by_ft
  linters    = { markdown = { 'markdownlint' } },    -- nvim-lint linters_by_ft
  parsers    = { 'markdown', 'markdown_inline' },    -- treesitter parsers
  plugins    = { { src = '...', ft = 'markdown', setup = function() ... end } }, -- optional, loaded on first matching FileType
}
```

`lua/lang/init.lua` reads every file in the folder once and merges them into a single table
that is cached for later calls. Kickstart's sections then use that table:

- **LSP (section 6):** merge `servers` into the `servers` table. Mason installs servers and `tools`.
- **Formatting (section 7):** merge `formatters` into `formatters_by_ft`.
- **Treesitter (section 9):** append `parsers` to the base parser list.
- **Lint (`kickstart/plugins/lint.lua`):** `linters_by_ft` comes from the merged `linters`.
- **Plugins:** downloaded with `vim.pack.add(..., { load = false })`, then `packadd` and `setup()`
  run on the first `FileType` event that matches.

## Starter language files
- `lua.lua`: moves kickstart's existing `lua_ls` and `stylua` config out of `init.lua`.
- `markdown.lua`: marksman, prettier, markdownlint (moved out of lint.lua), parsers, and
  render-markdown.nvim loaded only for markdown files.
- `toml.lua`: taplo (it handles both LSP and formatting), toml parser.

These cover the languages you had in LazyVim (markdown and toml extras) plus Lua for editing your config.
You can add more later by copying one of these files.

## Out of scope (do separately if wanted)
Porting `nvim.bak` colorscheme (catppuccin mocha/latte) and the trouble/emoji/explorer tweaks.

## Left to the builder
Exact merge helpers, error handling for a broken language file (warn and skip it), and how the
loader is wired into each section.
