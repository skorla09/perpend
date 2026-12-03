# FOLDER STRUCTURE

> **Establish the reference.**
> **Build with intention.**
> **Leave the workshop better than you found it.**

This chapter explains the repository layout and the responsibility of each location.

The folder structure is a form of architecture: it communicates intent before any file is read. Every directory has a single responsibility, and each file belongs to exactly one of them. If you know which directory handles a concern, you know where its implementation lives.

---

# THE LAYERED MODEL

Perpend follows a four-layer model, each dependent on the ones beneath it:

```
Configuration
     ↓
Plugin Integration
     ↓
Keymaps
     ↓
Documentation
```

The directories mirror the separation:

| Directory  | Responsibility |
| ---------- | -------------- |
| `lua/config/`  | Editor behavior and plugin options |
| `lua/plugins/` | Plugin lifecycle, dependencies, and lazy-loading |
| `lua/keymaps/` | User interactions and shortcuts |
| `docs/`        | Preserved knowledge behind the implementation |
| `lsp/`         | Native LSP per-server configuration |

---

# THE ROOT

- `init.lua` — the single entry point; loads `config.lazy`.
- `lua/config/lazy.lua` — bootstraps lazy.nvim, loads the global config and keymaps, then calls `require("lazy").setup("plugins")`.
- `lazy-lock.json` — pinned plugin versions managed by lazy.nvim. It is committed so installations are reproducible (`ADR-005`).
- `VERSION` — the current version, following Semantic Versioning (`ADR-006`).
- `CHANGELOG.md` — notable user-facing changes by release, in Keep a Changelog form.
- `stylua.toml` — StyLua configuration; two-space indentation for all Lua files.
- `install.sh` — installs the runtime files into the Neovim config directory.
- `update.sh` — applies the latest runtime files to an existing installation, keeping a backup.
- `AGENTS.md` — the always-loaded agent spine: read order, protocol summary, non-negotiables, path map.
- `harness/` — the agent harness: portable canon, Perpend overlay, and executable gates (ADR-008).
- `docs/` — the Handbook and Architecture Decision Records.
- `openspec/` — spec-driven change records for substantial features.
- `lsp/` — per-server configs consumed by Neovim's native LSP system.
- `.githooks/` — `pre-commit` and `commit-msg` wrappers installed via `scripts/install-hooks.sh`.
- `scripts/smoke.sh` — headless startup test with dashboard, notifier, configured-shell, and version assertions.
- Root-level scratch files (`*.tsx`, `*.js`, `*.py`, etc.) are not part of the configuration and are ignored only at the repository root.

---

# LUA/CONFIG/

Editor behavior and plugin options.

| File | Purpose |
| ---- | ------- |
| `options.lua`        | Neovim global options (`vim.opt`) |
| `autocmds.lua`       | Global autocommands |
| `diagnostics.lua`    | Diagnostics presentation (`vim.diagnostic.config`) |
| `lsp.lua`            | Enables LSP servers via `vim.lsp.enable()` |
| `lazy.lua`           | lazy.nvim bootstrap and global requires |
| `version.lua`        | `VERSION` lookup and the `:PerpendVersion` command |
| `<plugin>.lua`       | Setup options for a plugin, returned as a table for `opts`/`config()` |

Disabled plugin options are left as commented-out lines with the reason (see the optional fzf sorter in `lua/plugins/telescope.lua` and the disabled `lua/plugins/startup.lua`).

---

# LUA/PLUGINS/

One declaration file per plugin, named after the plugin repository (e.g. `telescope.lua`, `gitsigns.lua`, `mini-pairs.lua`).

Each file declares:

- source and version,
- dependencies,
- lazy-loading conditions (events, commands, keys),
- `opts` or `config()`,

and optionally a `keys` field provided by `lua/keymaps/`.

The plugin declaration owns the plugin's *lifecycle*. It does not own configuration data or user-facing behavior.

---

# LUA/KEYMAPS/

Organized by workflow or responsibility, not by plugin (ADR-001).

- `defaults.lua` — leader keys, window navigation, search, save/close.
- `diagnostics/` — diagnostic navigation and listing.
- `language/` — LSP actions and text objects.
- `git/` — gitsigns and fugitive mappings.
- `find/` — telescope mappings.
- `code/` — conform (format) and nvim-lint mappings.
- `explorer/` — neo-tree mappings.
- `init.lua` — loads the global keymap groups.

Plugin-owned keymaps remain with their plugin, returned as the `keys` field (ADR-001), or attached via `on_attach` (e.g. gitsigns).

---

# LSP/

One file per language server, loaded by Neovim's native LSP system when the
server is enabled.

| File | Server |
| ---- | ------ |
| `lsp/lua_ls.lua` | Lua (`lua-language-server`) |

The remaining servers (`bashls`, `vtsls`, `html`, `cssls`, `jsonls`, `vue_ls`,
`svelte`, `astro`, `mdx_analyzer`, `marksman`) use `nvim-lspconfig`'s built-in
configs and have no per-server file. Keys that a built-in config already defines
are overridden with
`vim.lsp.config()` in `lua/config/lsp.lua`, because `lsp/<name>.lua` files merge
before plugin runtime files and would lose overlapping keys (N-024).

---

# HARNESS/

The agent harness is split into three layers with one-directional dependencies (ADR-008):

| Path | Responsibility |
| ---- | -------------- |
| `harness/canon/` | Runtime-agnostic process: protocol, review rubric, annotated exemplars |
| `harness/project.md` | Perpend facts: plugins, LSP, keymaps, conventions, layout |
| `harness/gates/` | Executable checks; the only layer an adapter or CI needs to invoke |

`canon/` describes how work moves from request to release. `project.md` describes what Perpend is.
`gates/` enforces the mechanical rules and never gates judgment.

`AGENTS.md` is a spine that points into these paths; depth loads on demand.

---

# DOCS/

Preserved knowledge.

- `docs/handbook/` — the Perpend Handbook (philosophy, vision, principles, architecture, roadmap, style guide, folder structure, plugin guidelines, milestones, release process, research notes, integration patterns, agent guide).
- `docs/adr/` — Architecture Decision Records (`NNN-topic.md`).

---

# WHERE DOES X GO?

- A new plugin? → `lua/plugins/<name>.lua`, with `lua/config/<name>.lua` only if it needs options and `lua/keymaps/<path>` only if it has keymaps.
- A new editor option? → `lua/config/options.lua`.
- A new global keymap? → `lua/keymaps/defaults.lua` or the matching workflow group.
- A new LSP server requiring options? → `lsp/<server>.lua`. If the built-in
  config already defines that key, override it with `vim.lsp.config()` in
  `lua/config/lsp.lua` (N-024).
- A significant decision? → an ADR, and update `harness/project.md` if the facts change.
- A change to the engineering process? → `harness/canon/`, then the matching gate in `harness/gates/`.
- A new check on commits? → `harness/gates/`, wired through `.githooks/` and the CI workflow.
- A new release? → follow `docs/handbook/release-process.md` and update `VERSION` and `CHANGELOG.md`.
- Significant findings from research? → `docs/handbook/research-notes.md`.

When a new capability does not fit this layout, that is a signal that the architecture needs to evolve deliberately, not that a file should be placed arbitrarily.