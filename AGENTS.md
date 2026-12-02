# Perpend — Neovim Configuration Context for AI Agents

> **Establish the reference. Build with intention. Leave the workshop better than you found it.**

Perpend is a Neovim distribution and a software engineering learning project. The editor is the medium; engineering is the objective. Full rationale lives in the [Perpend Handbook](docs/handbook/README.md) and [Architecture Decision Records](docs/adr/).

## How Agents Should Work Here

The authoritative operational rules are in **`docs/handbook/agent-guide.md`** — read it before significant work. Essentials:

- **Establish the reference first.** Search the repo, read docs/ADRs, inspect the implementation, and consult current authoritative external docs before proposing changes. Never assume the roadmap changed or a decision was never made.
- **Source-of-truth order:** current implementation → ADRs → Handbook → external authoritative docs → this file. If sources conflict, stop and investigate.
- **Two passes:** first understand (no modifications), then implement the smallest appropriate change.
- **Milestones:** the roadmap (`docs/handbook/roadmap.md`) is authoritative — **Phase I — Foundation** is complete; **Phase II — Developer Productivity** is complete; **Phase III — User Experience** is complete; **Phase IV — Release & Distribution** is current. Never create a competing roadmap or invent project history.
- **Documentation is part of the product:** update affected docs with changes; record significant research in `handbook/research-notes.md` and decisions in ADRs. Every keymap needs a `desc`.
- **Stay in scope:** minimal changes, no silent direction changes; ask when uncertainty is high.

## Overview

- **Project:** Perpend (previously named "NVCode")
- **Neovim:** 0.12+ (tested on 0.12.6)
- **Plugin Manager:** lazy.nvim (bootstrapped in `lua/config/lazy.lua`)
- **Config Location:** `~/.config/nvim/`
- **No Mason** — LSP servers installed manually on `$PATH`, configured via native `vim.lsp.enable()`

## Architecture

Every plugin follows a **3-file pattern applied as-needed**:

| File                     | Purpose                                                                | Required?                        |
| ------------------------ | ---------------------------------------------------------------------- | -------------------------------- |
| `lua/plugins/<name>.lua` | Plugin declaration — source, version, deps, events, opts, config, keys | Always                           |
| `lua/config/<name>.lua`  | Setup options — returned table consumed by `opts` or `config()`        | Only if the plugin needs options |
| `lua/keymaps/<name>.lua` | Key mappings — returned table for `keys`, or function for `on_attach`  | Only if the plugin has keymaps   |

Create config/keymaps files only when the plugin actually needs them. For example, `mini.pairs` has no keymaps file (handled internally) and no config file (uses defaults).

Disabled config is left in place as commented-out lines with the reason (see telescope and startup below).

## Entry Point

`init.lua` loads `config.lazy`, which:

1. Sets `vim.g.node_host_prog`, bootstraps lazy.nvim, then loads `config.options`, `keymaps`, `config.autocmds`, `config.diagnostics`
2. Calls `require("lazy").setup("plugins")`
3. LSP servers enabled via the `nvim-lspconfig` plugin (`lazy = false`), which loads `config/lsp.lua` and iterates with `pcall(vim.lsp.enable, ...)`

## Plugins

| Plugin                      | Keymaps                                | Config                        | Notes                                                                                                       |
| --------------------------- | -------------------------------------- | ----------------------------- | ----------------------------------------------------------------------------------------------------------- |
| blink.cmp                   | —                                      | `config/blink.lua`            | Completion engine, V1 stable (`version = "1.*"`), `keys` not set (blink handles bindings internally)        |
| conform.nvim                | `keymaps/code/conform.lua`             | `config/conform.lua`          | Formatter, format on save, `<leader>cf` to format                                                           |
| gitsigns.nvim               | `keymaps/git/gitsigns.lua` (on_attach) | `config/gitsigns.lua`         | `lazy = false`, v2.0 on_attach pattern                                                                      |
| telescope.nvim              | `keymaps/find/telescope.lua`           | `config/telescope.lua`        | `opts` applies `<C-j>`/`<C-k>`; `cmd = "Telescope"` serves dashboard actions; fzf sorter disabled           |
| neo-tree.nvim               | `keymaps/explorer/neo-tree.lua`        | —                             | `<leader>e` toggle, `<leader>E` focus; runs on upstream defaults (no config file)                           |
| which-key.nvim              | `keymaps/which-key.lua`                | `config/which-key.lua`        | v3 spec format; `<leader>?` shows buffer-local keymaps                                                      |
| nvim-treesitter             | —                                      | `config/treesitter.lua`       | New setup + install API (no `configs.setup()`)                                                              |
| nvim-treesitter-textobjects | `keymaps/language/textobjects.lua`     | —                             | Select/move via treesitter queries, `vim.g.no_plugin_maps = true`                                           |
| nvim-ts-autotag             | —                                      | `config/autotag.lua`          | New standalone setup API (opts nested)                                                                      |
| lualine.nvim                | —                                      | `config/lualine.lua`          | Statusline with explicit sections; separators deliberately empty (no Nerd Font glyphs)                      |
| kanagawa.nvim               | —                                      | `config/kanagawa.lua`         | Active colorscheme (dragon), `lazy = false`, `priority = 1000`                                              |
| smear-cursor.nvim           | —                                      | `config/smear-cursor.lua`     | Cursor animation                                                                                            |
| snacks.nvim                 | —                                      | —                             | Dashboard + notifier (inline config in plugin spec), `lazy = false`, `priority = 1000`                      |
| vim-fugitive                | `keymaps/git/fugitive.lua`             | —                             | Git, cmd-triggered (`Git`, `G`, `Gwrite`, ...) + `<leader>gS`                                               |
| nvim-highlight-colors       | —                                      | `config/highlight-colors.lua` | Color value highlighting                                                                                    |
| catppuccin.nvim             | —                                      | —                             | Available for switching (`lazy = false`, `priority = 1000`)                                                 |
| tokyonight.nvim             | —                                      | —                             | Available for switching (`lazy = false`, `priority = 1000`)                                                 |
| mini.pairs                  | —                                      | —                             | Auto-pairs, `nvim-mini/mini.pairs`, event-triggered, uses defaults                                          |
| nvim-lint                   | `keymaps/code/nvim-lint.lua`           | `config/nvim-lint.lua`        | Linter, triggers on BufWritePost/InsertLeave, all calls wrapped in pcall                                    |
| nvim-lspconfig              | —                                      | `config/lsp.lua`              | `lazy = false`, native `vim.lsp.enable()` + `vim.lsp.config()` overrides; per-server configs in `lsp/*.lua` |
| lsp-file-operations         | —                                      | —                             | Depends on plenary.nvim and neo-tree.nvim                                                                   |
| diagnostics (global)        | `keymaps/diagnostics/init.lua`         | `config/diagnostics.lua`      | `[d`/`]d` navigation, `<leader>df` float, `<leader>dl` loclist                                              |
| defaults (global)           | `keymaps/defaults.lua`                 | `config/options.lua`          | Window nav, save/close, search, splits                                                                      |
| LSP (global)                | `keymaps/language/lsp.lua`             | —                             | gd, gD, `<leader>lr` rename, `<leader>la` code action; Neovim 0.12 `gr*` and `K` defaults preserved         |

## LSP Configuration

`nvim-lspconfig` is installed as a plugin (`lazy = false`) for its built-in `lsp/` server definitions, but server enabling and configuration uses Neovim's native LSP API.

On Neovim 0.12+, the pinned `nvim-lspconfig` skips defining `:LspInfo`/`:LspLog` because Neovim provides the native `:lsp` command. Use `:checkhealth vim.lsp` for the server overview and `vim.lsp.log.get_filename()` for the log (N-025).

One config file per server in `lsp/` — loaded by Neovim's native LSP system on `vim.lsp.enable()`:

| File             | Server | Source                |
| ---------------- | ------ | --------------------- |
| `lsp/lua_ls.lua` | Lua    | `lua-language-server` |

The remaining servers (`bashls`, `vtsls`, `html`, `cssls`, `jsonls`, `vue_ls`, `svelte`, `astro`, `mdx_analyzer`, `marksman`) use nvim-lspconfig's built-in configs. Keys that nvim-lspconfig already defines — the `vue` filetype for `vtsls`, `xhtml` for `html`, `sass` for `cssls`, `markdown.mdx` for `mdx_analyzer`, and `markdown.mdx` for `marksman` — are overridden with `vim.lsp.config()` in `config/lsp.lua`. A local `lsp/<name>.lua` merges _before_ plugin runtime files, so it would lose those keys (N-024).

Servers enabled via `config/lsp.lua` loaded by the `nvim-lspconfig` plugin (`lazy = false`):

| Server         | Binary                        | Notes                                                     |
| -------------- | ----------------------------- | --------------------------------------------------------- |
| `lua_ls`       | `lua-language-server`         | Lua                                                       |
| `bashls`       | `bash-language-server`        | Bash/Shell (`sh` and `bash`)                              |
| `vtsls`        | `vtsls`                       | TypeScript/TSX and Vue (with `@vue/typescript-plugin`)    |
| `html`         | `vscode-html-language-server` | HTML and XHTML                                            |
| `cssls`        | `vscode-css-language-server`  | CSS/SCSS/Less/Sass                                        |
| `jsonls`       | `vscode-json-language-server` | JSON/JSONC; no schema catalog is bundled                  |
| `vue_ls`       | `vue-language-server`         | Vue SFC HTML/CSS sections                                 |
| `svelte`       | `svelteserver`                | Svelte                                                    |
| `astro`        | `astro-ls`                    | Astro; needs TypeScript `<= 6.x`                          |
| `mdx_analyzer` | `mdx-language-server`         | MDX (`markdown.mdx`)                                      |
| `marksman`     | `marksman`                    | Markdown (`markdown` only; MDX belongs to `mdx_analyzer`) |

The same table drives a one-time `FileType` hint that names the missing binary and its install command. The hint checks the project's `node_modules/.bin` as well as `$PATH`, and appears in a notification and briefly in the statusline.

## Keymaps (Global)

Loaded by `keymaps/init.lua`: `defaults`, `diagnostics`, `language.lsp`, `ui`.

**`lua/keymaps/defaults.lua`:**

- `<leader>` = Space
- `<C-h/j/k/l>` = Window navigation
- `<leader>h` = Clear search highlight
- `<leader>w` = Save
- `<leader>q` = Close window
- `<leader>x` = Save and close

**`lua/keymaps/diagnostics/init.lua`:**

- `[d` / `]d` = Previous / Next diagnostic
- `<leader>df` = Float diagnostics
- `<leader>dl` = Diagnostics list

**`lua/keymaps/language/lsp.lua`:** gd, gD, `<leader>lr` rename, `<leader>la` code actions. Neovim 0.12's default `K`, `gra`, `gri`, `grn`, `grr`, `grt`, and `grx` are intentionally left untouched.

**`lua/keymaps/ui.lua`:**

- `<leader>uc` = Cycle colorscheme
- `<leader>us` = Show current colorscheme

**Which-key groups** (`config/which-key.lua`): `<leader>g` Git, `<leader>l` Language, `<leader>f` Find, `<leader>c` Code, `<leader>u` UI. Empty groups are added only when their feature exists.

## Important Conventions

- **Branching**: `main` is release-only and branch-protected; every change lands on `dev` through short-lived `feature/`/`fix/`/`docs/` branches. Releases are promoted by fast-forwarding `main` to `dev` (ADR-007)
- **Never add mason.nvim, mason-lspconfig.nvim** — servers on `$PATH` only
- **LSP**: Use `vim.lsp.enable()` + `vim.lsp.config()`, NOT `require("lspconfig").X.setup()`
- **nvim-lspconfig**: Installed for its built-in `lsp/` server definitions only — server configs use native `vim.lsp.enable()` + `vim.lsp.config()`, NOT `require("lspconfig").X.setup()`. On Neovim 0.12+, the pinned revision does not define `:LspInfo`/`:LspLog`; use `:checkhealth vim.lsp` (N-025). Per-server configs in `lsp/*.lua` are consumed natively by Neovim 0.12+
- **Gitsigns**: `lazy = false` (must load at startup), keymaps via `on_attach`
- **Treesitter**: Uses new `nvim-treesitter/nvim-treesitter` with `setup()` + `install()` API (no `configs.setup()`). Highlighting is a consumer responsibility: `config/autocmds.lua` calls `pcall(vim.treesitter.start, 0)` on `FileType` (ADR-003, N-018)
- **nvim-ts-autotag**: Uses new standalone setup with nested `opts` key
- **lualine**: `theme = "auto"` (auto-detects colorscheme)
- **lsp-file-operations**: Must list neo-tree as dependency for correct loading order
- **vim-fugitive**: cmd-triggered, lazyloaded via keys
- **vim-oscyank**: REMOVED (Neovim 0.10+ has native OSC52)
- **blink.cmp**: `keys` field NOT set — blink handles keybindings internally via `keymap.preset`; setting `keys` breaks lazy loading
- **nvim-lint**: Uses `pcall(lint.try_lint)` in autocmds to prevent missing linters from crashing other plugins — triggers on BufWritePost/InsertLeave
- **Shell**: `&shell` keeps Neovim's default (`$SHELL`, or `sh` when unset) so `:!` and `:terminal` use the user's shell; `lua/config/options.lua` falls back to `exepath("bash")` (then `sh`) only when the configured shell is not executable. Never hardcode an absolute shell path
- **Keymaps**: every mapping includes a descriptive `desc` for discoverability and Which-key integration (ADR-001)
- **Dead config**: disabled/experimental config stays as commented-out lines with an explanatory note (telescope fzf sorter, startup declaration)
- **Decisions**: significant architectural decisions go in `docs/adr/`; engineering rationale in the Handbook; research findings in `handbook/research-notes.md`
- **Node.js**: `vim.g.node_host_prog` set inline in `lua/config/lazy.lua` only when `exepath("node")` returns a path. A standalone Node.js path management utility (`lua/config/nodejs.lua`) exists but is not loaded by default — available for manual use or future integration
- **Lockfile**: `lazy-lock.json` is committed (ADR-005). Update plugins with `:Lazy update` and commit the lockfile with the related change
- **Releases**: semantic versioning with annotated `vX.Y.Z` tags from `main`, published manually from the GitHub UI (ADR-006, ADR-007). `VERSION` is the source of truth; update `CHANGELOG.md` and follow `docs/handbook/release-process.md`. `:PerpendVersion` reports the installed version
- **Lazy-loaded keymaps**: require plugin modules inside the keymap callbacks, never at file scope; lazy.nvim evaluates `keys` during spec loading (N-019)

## File Structure

```
~/.config/nvim/
├── init.lua
├── lazy-lock.json
├── VERSION
├── CHANGELOG.md
├── stylua.toml
├── README.md
├── LICENSE
├── install.sh
├── update.sh
├── AGENTS.md
├── docs/
│   ├── adr/
│   │   ├── 001-keymap-architecture.md
│   │   ├── 002-plugin-configuration.md
│   │   ├── 003-treesitter-subsystem.md
│   │   ├── 004-native-lsp-no-mason.md
│   │   ├── 005-committed-plugin-lockfile.md
│   │   ├── 006-semantic-versioning.md
│   │   └── 007-branching-model.md
│   └── handbook/
│       ├── agent-guide.md
│       ├── architecture.md
│       ├── folder-structure.md
│       ├── integration-patterns.md
│       ├── milestones.md
│       ├── philosophy.md
│       ├── plugin-guidelines.md
│       ├── principles.md
│       ├── README.md
│       ├── release-process.md
│       ├── research-notes.md
│       ├── roadmap.md
│       ├── style-guide.md
│       └── vision.md
├── openspec/
│   ├── config.yaml
│   └── changes/
├── scripts/
│   └── smoke.sh
├── lsp/
│   └── lua_ls.lua
├── lua/
│   ├── config/
│   │   ├── autocmds.lua
│   │   ├── autotag.lua
│   │   ├── blink.lua
│   │   ├── colorschemes.lua
│   │   ├── conform.lua
│   │   ├── diagnostics.lua
│   │   ├── gitsigns.lua
│   │   ├── highlight-colors.lua
│   │   ├── kanagawa.lua
│   │   ├── lazy.lua
│   │   ├── lsp.lua
│   │   ├── lualine.lua
│   │   ├── nodejs.lua
│   │   ├── nvim-lint.lua
│   │   ├── options.lua
│   │   ├── smear-cursor.lua
│   │   ├── telescope.lua
│   │   ├── treesitter.lua
│   │   ├── version.lua
│   │   └── which-key.lua
│   ├── keymaps/
│   │   ├── code/
│   │   │   ├── conform.lua
│   │   │   └── nvim-lint.lua
│   │   ├── diagnostics/
│   │   │   └── init.lua
│   │   ├── explorer/
│   │   │   └── neo-tree.lua
│   │   ├── find/
│   │   │   └── telescope.lua
│   │   ├── git/
│   │   │   ├── fugitive.lua
│   │   │   └── gitsigns.lua
│   │   ├── language/
│   │   │   ├── lsp.lua
│   │   │   └── textobjects.lua
│   │   ├── defaults.lua
│   │   ├── init.lua
│   │   ├── ui.lua
│   │   └── which-key.lua
│   └── plugins/
│       ├── autotag.lua
│       ├── blink.lua
│       ├── catppuccin.lua
│       ├── conform.lua
│       ├── dashboard.lua
│       ├── fugitive.lua
│       ├── gitsigns.lua
│       ├── highlight-colors.lua
│       ├── kanagawa.lua
│       ├── lsp-file-operations.lua
│       ├── lsp.lua
│       ├── lualine.lua
│       ├── mini-pairs.lua
│       ├── neo-tree.lua
│       ├── nvim-lint.lua
│       ├── smear_cursor.lua
│       ├── startup.lua (disabled)
│       ├── telescope.lua
│       ├── tokyonight.lua
│       ├── treesitter-textobjects.lua
│       ├── treesitter.lua
│       └── which-key.lua
```

> Root-level scratch files (`*.tsx`, `*.js`, `*.py`, `ripple.html`, `tsconfig.json`, etc.) are not part of the config.
