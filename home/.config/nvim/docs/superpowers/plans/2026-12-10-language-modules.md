# Language Modules Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One file per language in `lua/lang/` drives LSP, Mason installs, formatting, linting, treesitter parsers and filetype-lazy plugins in kickstart.nvim.

**Architecture:** `lua/lang/init.lua` scans sibling files, merges their tables into one cached table, and exposes a plugin lazy-loader. Kickstart's existing sections in `init.lua` (6 LSP, 7 formatting, 9 treesitter) and `lua/kickstart/plugins/lint.lua` read from that merged table instead of hard-coded values.

**Tech Stack:** Neovim 0.12.7, `vim.pack`, nvim-lspconfig + mason + mason-tool-installer, conform.nvim, nvim-lint, nvim-treesitter (main branch).

**Spec:** `docs/language-modules-design.md`

## Global Constraints

- No lazy.nvim, no LazyVim code; plugins are added only with `vim.pack.add`.
- Only what a language file lists is installed — no defaults beyond kickstart's base parser list.
- Startup must not be slower than plain kickstart (baseline: `nvim --headless +qa` ≈ 0.1s).
- A broken language file warns (`vim.notify`, WARN level) and is skipped; Neovim still starts.
- `~/.config/nvim` is not a git repo: there are no commit steps. Each task ends with its verification instead.
- Tests are Lua scripts run headless: `nvim --headless -l tests/<file>.lua` from `~/.config/nvim`; a script exits non-zero (`os.exit(1)`) on failure and prints `OK` on success.

## Review Focus

1. A language file with a syntax error or that returns a non-table → warning, other languages still load (test in Task 1).
2. Opening a file straight from the shell (`nvim README.md`) → that first buffer's lazy plugin loads (test in Task 3).
3. Two files touching the same filetype, parser, tool or server → merged with no duplicates and no error (test in Task 1).
4. Empty `lang/` folder → empty merged table, kickstart base setup still works (test in Task 1).
5. Startup time regresses because a lazy plugin got loaded eagerly (check in Task 3).

---

### Task 1: Loader and merge

**Files:**
- Create: `lua/lang/init.lua`
- Test: `tests/lang_loader_test.lua`, fixtures in `tests/fixtures/lang_ok/`, `tests/fixtures/lang_broken/`, `tests/fixtures/lang_empty/` (empty folder; create with a `.keep` file)

**Interfaces:**
- Produces:
  - `require('lang').load(dir?: string) -> Merged`. With `dir` nil, it reads `stdpath('config')/lua/lang` and caches the result. With `dir` given, no cache (for tests). Skips `init.lua` and non-`.lua` files. Loads files via `loadfile` + `pcall`.
  - `Merged = { servers: table<string, vim.lsp.Config>, tools: string[], formatters: table<string, string[]>, linters: table<string, string[]>, parsers: string[], plugins: LangPlugin[] }`. Every key is always present (empty table when unused).
  - `LangPlugin = { src: string, name?: string, ft: string|string[], setup?: fun() }`. `name` defaults to the last path part of `src`.
- Merge rules: `servers` → `vim.tbl_deep_extend('force')` per server name. `tools`, `parsers` → list append, deduped, order kept. `formatters`, `linters` → per filetype list append, deduped. `plugins` → list append.

- [ ] **Step 1: Write the fixtures and the failing test**

Fixtures: `lang_ok/a.lua` returns `{ servers = { foo = { cmd = {'a'} } }, tools = {'t1'}, formatters = { md = {'f1'} }, linters = { md = {'l1'} }, parsers = {'p1'}, plugins = { { src = 'https://github.com/x/plug.nvim', ft = 'md' } } }`. `lang_ok/b.lua` returns `{ servers = { foo = { settings = { x = 1 } } }, tools = {'t1','t2'}, formatters = { md = {'f1','f2'} }, parsers = {'p1','p2'} }`. `lang_ok/init.lua` contains `error('must be skipped')`. `lang_broken/bad.lua` has a syntax error; `lang_broken/notable.lua` returns `42`; `lang_broken/good.lua` returns `{ parsers = {'g'} }`.

`tests/lang_loader_test.lua` adds the config to `package.path` (`lua/?.lua;lua/?/init.lua`), overrides `vim.notify` to record calls, and asserts:
```lua
local m = L.load('tests/fixtures/lang_ok')
eq(m.servers.foo, { cmd = {'a'}, settings = { x = 1 } })
eq(m.tools, {'t1','t2'})
eq(m.formatters.md, {'f1','f2'})
eq(m.linters.md, {'l1'})
eq(m.parsers, {'p1','p2'})
eq(#m.plugins, 1); eq(m.plugins[1].name, 'plug.nvim')
local b = L.load('tests/fixtures/lang_broken')
eq(b.parsers, {'g'}); eq(#warnings, 2)
local e = L.load('tests/fixtures/lang_empty')
eq(e, { servers = {}, tools = {}, formatters = {}, linters = {}, parsers = {}, plugins = {} })
```
(Sort `tools`/`parsers` before comparing only if file iteration order differs; `vim.fs.dir` order is unspecified, so sort the file names in the loader to make it deterministic.)

- [ ] **Step 2: Run it and confirm it fails**

Run: `nvim --headless -l tests/lang_loader_test.lua`
Expected: error `module 'lang' not found`.

- [ ] **Step 3: Implement `load(dir)` in `lua/lang/init.lua`** following the interface and merge rules above. Warn with the file name and error text.

- [ ] **Step 4: Run it and confirm it passes**

Run: `nvim --headless -l tests/lang_loader_test.lua`
Expected: `OK`, exit 0.

---

### Task 2: Wire kickstart to the merged table; move Lua out

**Files:**
- Create: `lua/lang/lua.lua`
- Modify: `init.lua` section 6 (`local servers = {...}` ~line 735, `ensure_installed` ~line 804), section 7 (`formatters_by_ft` ~line 842), section 9 (`local parsers` line 951)
- Modify: `lua/kickstart/plugins/lint.lua` (`lint.linters_by_ft`)
- Test: `tests/lang_wiring_test.lua`

**Interfaces:**
- Consumes: `require('lang').load()` from Task 1.
- Produces: no new API; kickstart now reads `servers`, `tools`, `formatters`, `linters`, `parsers` from the merged table.

- [ ] **Step 1: Write the failing test**

`tests/lang_wiring_test.lua` sources the real config (`vim.cmd.source(vim.fn.stdpath('config')..'/init.lua')`) with `vim.notify` recorded, then asserts:
```lua
assert(vim.lsp.config.lua_ls ~= nil and vim.lsp.is_enabled('lua_ls'))
assert(vim.lsp.is_enabled('stylua'))
assert(not init_lua_text:find('lua_ls = {', 1, true))   -- Lua config no longer in init.lua
assert(require('lang').load().servers.lua_ls)
```
Run it as: `nvim --headless -u NONE -l tests/lang_wiring_test.lua`.

- [ ] **Step 2: Run it and confirm it fails** — fails on the `init_lua_text` assertion.

- [ ] **Step 3: Move `lua_ls` and `stylua` entries verbatim into `lua/lang/lua.lua`** as `return { servers = { stylua = {}, lua_ls = {...} }, parsers = { 'lua', 'luadoc' } }`.

- [ ] **Step 4: Wire the sections.** In each, call `local lang = require('lang').load()` and:
  - Section 6: `local servers = lang.servers` (leave the commented examples as a pointer to `lua/lang/`); `vim.list_extend(ensure_installed, lang.tools)`.
  - Section 7: `formatters_by_ft = lang.formatters` (keep kickstart's commented examples).
  - Section 9: append `lang.parsers` to the base list, dedupe, before `install`.
  - `lint.lua`: `lint.linters_by_ft = require('lang').load().linters` (removes the hard-coded markdown entry; markdown moves in Task 3).

- [ ] **Step 5: Run the tests**

Run: `nvim --headless -u NONE -l tests/lang_wiring_test.lua && nvim --headless -l tests/lang_loader_test.lua`
Expected: `OK` twice.

---

### Task 3: Lazy plugins and the markdown/toml starter files

**Files:**
- Modify: `lua/lang/init.lua` (add `setup_plugins`)
- Modify: `init.lua` section 10 (call `setup_plugins`)
- Create: `lua/lang/markdown.lua`, `lua/lang/toml.lua`
- Test: `tests/lang_plugins_test.lua`

**Interfaces:**
- Consumes: `load()` and `LangPlugin` from Task 1.
- Produces: `require('lang').setup_plugins(plugins?: LangPlugin[])`, defaulting to `load().plugins`. It calls `vim.pack.add(specs, { load = function() end })` so nothing loads at startup, then creates one `FileType` autocmd per plugin (pattern = its `ft`, `once = true`) that runs `vim.cmd.packadd(name)` then `setup()` if given.

- [ ] **Step 1: Write the starter files**
  - `markdown.lua`: `servers = { marksman = {} }`, `tools = { 'prettier', 'markdownlint' }`, `formatters = { markdown = { 'prettier' } }`, `linters = { markdown = { 'markdownlint' } }`, `parsers = { 'markdown', 'markdown_inline' }`, `plugins = { { src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim', ft = 'markdown', setup = function() require('render-markdown').setup {} end } }`.
  - `toml.lua`: `servers = { taplo = {} }`, `parsers = { 'toml' }` (taplo formats through conform's `lsp_format = 'fallback'`).

- [ ] **Step 2: Write the failing test**

`tests/lang_plugins_test.lua` sources the config, then asserts:
```lua
assert(package.loaded['render-markdown'] == nil)        -- not loaded at startup
vim.cmd.edit('tests/fixtures/sample.md')                 -- create fixture with '# Hi'
assert(package.loaded['render-markdown'] ~= nil)        -- loaded on FileType
assert(vim.lsp.is_enabled('marksman') and vim.lsp.is_enabled('taplo'))
assert(vim.deep_equal(require('lint').linters_by_ft.markdown, { 'markdownlint' }))
assert(vim.deep_equal(require('conform').formatters_by_ft.markdown, { 'prettier' }))
```
A second case covers Review Focus 2: `nvim --headless tests/fixtures/sample.md -c "lua assert(package.loaded['render-markdown']); print('OK')" -c qa` prints `OK`.

- [ ] **Step 3: Run it and confirm it fails** — fails on `render-markdown` not loaded.

- [ ] **Step 4: Implement `setup_plugins` and call `require('lang').setup_plugins()` in section 10, right after `require 'custom.plugins'`.**

- [ ] **Step 5: Run all tests and the startup check**

Run: `for t in tests/lang_*_test.lua; do nvim --headless -u NONE -l $t || break; done`, then the second-case command from Step 2.
Expected: `OK` for each.

Startup: `nvim --headless --startuptime /tmp/st.log +qa && tail -1 /tmp/st.log` (use the scratchpad path). Expected: total within ~10% of the pre-change baseline; `grep render-markdown` on the log finds nothing.
