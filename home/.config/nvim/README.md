# Neovim config

Started from kickstart.nvim, restructured. Uses Neovim 0.12's built-in `vim.pack`.

- `init.lua` — loads everything below
- `lua/config/` — options, keymaps, autocmds, plugin-manager helpers, `:checkhealth config`
- `lua/plugins/` — one file per plugin, loaded automatically in alphabetical order
- `lua/lang/` — one file per language (see `lua/lang/init.lua` for the fields)

## Plugins

- **Add:** create `lua/plugins/<name>.lua` with `vim.pack.add { ... }` and its `setup()`. Restart; you're asked to install it.
- **Turn off:** rename it to `<name>.lua.off`.
- **Remove:** delete the file. On the next start you're asked whether to delete plugins no file uses anymore.
- **Load first:** give the file a leading number, e.g. `00-colors.lua`.
- **Update all:** `:lua vim.pack.update()`

## Adding a language

Copy a file in `lua/lang/` (e.g. `toml.lua`) to `lua/lang/<name>.lua` and fill in the
fields you need. Restart Neovim; Mason installs the tools.

## Tests

    for t in tests/*_test.lua; do nvim --headless -u NONE -l $t; done

Each prints `OK` on success.
