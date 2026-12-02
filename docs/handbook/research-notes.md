# RESEARCH NOTES

> **Establish the reference.**
> **Build with intention.**
> **Leave the workshop better than you found it.**

This chapter records what Perpend learned through investigation.

Research Notes preserve *knowledge*: technology evaluations, plugin investigations, version differences, API changes, rejected alternatives, and lessons learned from authoritative documentation. Architecture Decision Records preserve *decisions*. A research investigation may lead to an ADR, but the two documents serve different purposes (`agent-guide.md` section 3).

Each note identifies the relevant version, source, and date so that another engineer can trace where a conclusion came from.

---

# NOTES

## N-001: Native LSP configuration in Neovim

- **Technology:** Neovim native LSP
- **Version Investigated:** Neovim 0.12.2
- **Perpend Version:** Neovim 0.12.2
- **Source:** Neovim documentation and running implementation
- **Finding:** `vim.lsp.enable()` enables a server from the default config, and `vim.lsp.config()` provides per-server configuration consumed natively. This removes the need for `nvim-lspconfig`'s `require("lspconfig").X.setup()` pattern for enabling and configuration.
- **Impact:** Perpend enables servers via `config/lsp.lua` iterating `pcall(vim.lsp.enable, server)` and stores per-server options in `lsp/lua_ls.lua`. `nvim-lspconfig` is installed (`lazy = false`) only for utility commands like `:LspInfo`.
  - **Update (2026-11-17):** On Neovim 0.12.6 the pinned `nvim-lspconfig` no longer defines `:LspInfo` or `:LspLog`; the native `:lsp` command makes the plugin return early. Use `:checkhealth vim.lsp` and `vim.lsp.log.get_filename()` instead. The plugin is still installed for its built-in `lsp/` server definitions. See N-025.
- **Conclusion:** Sticking with the native API is recommended. Decision recorded in `ADR-004`.
- **Date:** 2026-08-19

---

## N-002: No Mason — servers on `$PATH`

- **Technology:** mason.nvim / mason-lspconfig.nvim (evaluated, rejected)
- **Version Investigated:** Current mainstream guidance as of investigation
- **Perpend Version:** — (not adopted)
- **Source:** Project conventions documented in `AGENTS.md`
- **Finding:** Manager-managed server installation adds a dependency and an abstraction layer without owning real behavior. LSP servers installed manually on `$PATH` behave like any other system tool and avoid plugin-managed version drift.
- **Impact:** Perpend does not use Mason. This is a hard constraint for contributors.
- **Conclusion:** No change; the decision is recorded in `ADR-004`.
- **Date:** 2026-08-19

---

## N-003: New nvim-treesitter setup and install API

- **Technology:** nvim-treesitter
- **Version Investigated:** `main` branch (commit `a2f69447` per `lazy-lock.json`; the original investigation used `61df8498`)
- **Perpend Version:** same
- **Source:** Official repository `nvim-treesitter/nvim-treesitter`
- **Finding:** The modern API uses `setup()` plus `install()`; the legacy `require("nvim-treesitter.configs").setup()` (`configs.setup()`) is replaced.
- **Impact:** Perpend's `config/treesitter.lua` lists parsers and is consumed by the new API. No legacy `configs.setup()` call.
- **Conclusion:** Continue with the new API. Architectural model documented in `ADR-003`.
- **Date:** 2026-08-19

---

## N-004: blink.cmp internal keybindings and lazy loading

- **Technology:** blink.cmp (completion)
- **Version Investigated:** V1 series (`version = "1.*"`), `main` commit `78336bc8`
- **Perpend Version:** same
- **Source:** Official repository `Saghen/blink.cmp`, project repository inspection
- **Finding:** blink.cmp handles keybindings internally via `keymap.preset`. Setting a plugin-level `keys` field in the Lazy spec interferes with lazy loading.
- **Impact:** Perpend does not define a `keys` field for blink.cmp; bindings are configured through `config/blink.lua`.
- **Conclusion:** Keep `keys` unset for blink.cmp. Stated in `AGENTS.md` conventions.
- **Date:** 2026-08-19

---

## N-005: nvim-lint resilience with missing linters

- **Technology:** nvim-lint
- **Version Investigated:** `master` commit `52107ce2` per `lazy-lock.json` (the original investigation used `a219b2c9`)
- **Perpend Version:** same
- **Source:** Official repository `mfussenegger/nvim-lint`, running implementation
- **Finding:** Calling `lint.try_lint` can fail when the expected linter binary is missing. Wrapping calls in `pcall` prevents a missing linter from crashing unrelated plugins on BufWritePost/InsertLeave.
- **Impact:** Perpend wraps all `lint.try_lint` calls in `pcall`; the manual lint keymap (`keymaps/code/nvim-lint.lua`) does the same and notifies on completion.
- **Conclusion:** Keep the `pcall` pattern.
- **Date:** 2026-08-19

---

## N-006: Dead config convention

- **Technology:** Configuration discipline (non-technical practice)
- **Perpend Version:** current
- **Source:** Project conventions documented in `AGENTS.md`
- **Finding:** Disabled or experimental configuration kept as commented-out lines with an explanatory note preserves context and makes re-enabling intentional. Examples: `config/telescope.lua` (setup + fzf extension commented out), `config/neo-tree.lua` (`opts` commented out), `plugins/which-key.lua` (`keys` commented out).
  - **Update (2026-11-16):** The telescope example is obsolete — `config/telescope.lua` is now wired through `opts`; only the optional fzf sorter remains commented out. See N-023. The neo-tree example is also obsolete: `config/neo-tree.lua` was a no-op (sole setting `hijack_netrw_behavior = "open_default"` is already the default) and was deleted, so neo-tree now runs on upstream defaults with no config file. The which-key example is obsolete too: `lua/plugins/which-key.lua` now wires `keys` normally. The convention still stands for genuinely disabled config such as `lua/plugins/startup.lua` and the fzf sorter in `lua/plugins/telescope.lua`.
- **Impact:** Contributors find rejected or deferred options next to their decision instead of lost to history.
- **Conclusion:** Keep the convention; captured in `plugin-guidelines.md`.
- **Date:** 2026-08-19

---

## N-007: vim-oscyank removal — native OSC52

- **Technology:** vim-oscyank (removed)
- **Version Investigated:** end-of-life for Perpend purposes
- **Perpend Version:** — (not installed)
- **Source:** Neovim release notes (OSC52 support in Neovim 0.10+)
- **Finding:** Neovim 0.10+ has native OSC52 support for copy-to-clipboard over SSH; the plugin provided no capability Neovim core lacked.
- **Impact:** Plugin removed from Perpend; no replacement configured.
- **Conclusion:** Removal was correct; documented in `AGENTS.md`.
- **Date:** 2026-08-19

---

## N-008: Testing framework exclusion — agnostic approach

- **Technology:** neotest, vim-test (evaluated, excluded from default)
- **Version Investigated:** Current mainstream distributions (2026)
- **Perpend Version:** — (not adopted)
- **Source:** Distribution analysis (LazyVim, NvChad, AstroNvim, kickstart.nvim)
- **Finding:** No major Neovim distribution includes a testing framework by default. LazyVim offers neotest as an optional extra via `:LazyExtras`. NvChad and kickstart.nvim do not include testing at all. AstroNvim provides it as an optional community extra.
- **Impact:** Perpend does not include testing plugins. Testing is project-specific and should be configured per-project.
- **Conclusion:** Testing is excluded from Perpend's default plugins. Users can follow integration patterns in `handbook/integration-patterns.md`.
- **Date:** 2026-09-14

---

## N-009: Debugging (DAP) exclusion — workflow-dependent

- **Technology:** nvim-dap, nvim-dap-ui (evaluated, excluded from default)
- **Version Investigated:** Current mainstream distributions (2026)
- **Perpend Version:** — (not adopted)
- **Source:** Distribution analysis (LazyVim, NvChad, AstroNvim, kickstart.nvim)
- **Finding:** Debugging inclusion is split. AstroNvim and LunarVim include DAP by default as "IDE-like" distributions. LazyVim offers it as an optional extra. NvChad does not include it. kickstart.nvim provides a commented-out example. The author of nvim-dap states: "Debug adapter installations are out of scope. It's not the business of an editor plugin to re-invent a package manager."
- **Impact:** Perpend does not include DAP plugins. Many developers debug outside Neovim (print/log statements, VS Code, JetBrains).
- **Conclusion:** Debugging is excluded from Perpend's default plugins. Users can follow integration patterns in `handbook/integration-patterns.md`.
- **Date:** 2026-09-14

---

## N-010: Task runner exclusion — terminal suffices

- **Technology:** overseer.nvim, vim-dispatch (evaluated, excluded from default)
- **Version Investigated:** Current mainstream distributions (2026)
- **Perpend Version:** — (not adopted)
- **Source:** Distribution analysis (LazyVim, NvChad, AstroNvim, kickstart.nvim)
- **Finding:** Task runners are not universally included. LazyVim offers overseer.nvim as an optional extra. NvChad, AstroNvim, and kickstart.nvim do not include task runners by default. Most developers use terminal commands, `:!`, or tmux for task execution.
- **Impact:** Perpend does not include task runner plugins. Terminal commands and `:!` suffice for most users.
- **Conclusion:** Task runners are excluded from Perpend's default plugins. Users can follow integration patterns in `handbook/integration-patterns.md`.
- **Date:** 2026-09-14

---

## N-011: Terminal integration exclusion — documented pattern

- **Technology:** toggleterm.nvim, snacks.nvim (evaluated, excluded from default)
- **Version Investigated:** Current mainstream distributions (2026)
- **Perpend Version:** — (not adopted)
- **Source:** Distribution analysis (LazyVim, NvChad, AstroNvim, kickstart.nvim)
- **Finding:** All major distributions include terminal integration by default. LazyVim uses snacks.nvim. NvChad includes a built-in terminal module. AstroNvim uses toggleterm.nvim. kickstart.nvim provides minimal built-in support.
- **Impact:** Perpend does not include terminal integration plugins. This is a deviation from the ecosystem norm.
- **Conclusion:** Terminal integration is excluded from Perpend's default plugins to maintain minimalism. Users who need it can follow integration patterns in `handbook/integration-patterns.md`.
- **Date:** 2026-09-14

---

## N-012: Session persistence exclusion — documented pattern

- **Technology:** persistence.nvim, resession.nvim (evaluated, excluded from default)
- **Version Investigated:** Current mainstream distributions (2026)
- **Perpend Version:** — (not adopted)
- **Source:** Distribution analysis (LazyVim, NvChad, AstroNvim, kickstart.nvim)
- **Finding:** Session persistence is included by default in LazyVim (persistence.nvim) and AstroNvim (resession.nvim). NvChad and kickstart.nvim do not include it. Project switching (project.nvim) is typically optional.
- **Impact:** Perpend does not include session persistence plugins. Users who frequently switch between projects may miss this feature.
- **Conclusion:** Session persistence is excluded from Perpend's default plugins. Users can follow integration patterns in `handbook/integration-patterns.md`.
- **Date:** 2026-09-14

---

## N-013: Dashboard plugin selection — snacks.nvim vs startup.nvim

- **Technology:** snacks.nvim, startup.nvim (evaluated, snacks.nvim adopted)
- **Version Investigated:** snacks.nvim latest, startup.nvim 502 stars
- **Perpend Version:** — (adopted)
- **Source:** GitHub repository analysis and feature comparison
- **Finding:** snacks.nvim is maintained by folke (lazy.nvim author) with 16k+ stars, MIT license, and active development. startup.nvim has 502 stars, GPL license, and lower adoption. snacks.nvim provides dashboard, notifier, and other UI modules in a single plugin.
- **Impact:** Perpend replaces startup.nvim with snacks.nvim for the dashboard. This provides better maintenance, more features, and consistency with the lazy.nvim ecosystem.
- **Conclusion:** snacks.nvim adopted for dashboard. Decision documented in openspec change `dashboard-replace-startup`.
- **Date:** 2026-09-14

---

## N-014: Statusline enhancement — lualine.nvim configuration

- **Technology:** lualine.nvim
- **Version Investigated:** Current lualine.nvim
- **Perpend Version:** — (adopted)
- **Source:** lualine.nvim documentation and best practices
- **Finding:** Minimal `theme = "auto"` configuration lacks essential developer information. Enhanced configuration with explicit sections, separators, and components provides better visibility into file state, LSP connections, and editing context.
- **Impact:** Perpend enhances lualine.nvim with proper section separators (, ), component separators (, ), and explicit section configuration.
  - **Update (2026-11-17):** The delivered config sets both separator pairs to empty strings, so the statusline stays glyph-free and readable in any terminal font. The enhancement is the explicit section/component layout; LSP server-name and indentation components were not added. `AGENTS.md` and `lua/config/lualine.lua` now describe the delivered result.
- **Conclusion:** Enhanced lualine.nvim configuration adopted. Decision documented in openspec change `statusline-enhance`.
- **Date:** 2026-09-14

---

## N-015: Notification system — snacks.nvim notifier

- **Technology:** snacks.nvim notifier module
- **Version Investigated:** snacks.nvim latest
- **Perpend Version:** — (adopted)
- **Source:** snacks.nvim documentation and integration patterns
- **Finding:** snacks.nvim provides a built-in notifier module that can be used for LSP progress, plugin notifications, and user messages. It integrates with `vim.notify()` and provides a consistent notification UI.
- **Impact:** Perpend adopts snacks.nvim notifier for LSP progress notifications with LspProgress autocmd. This provides visual feedback for background operations.
- **Conclusion:** snacks.nvim notifier adopted. Decision documented in openspec change `notifications`.
- **Date:** 2026-09-14

---

## N-016: Which-key enablement — keymap discoverability

- **Technology:** which-key.nvim
- **Version Investigated:** which-key.nvim v3
- **Perpend Version:** — (adopted)
- **Source:** which-key.nvim documentation and best practices
- **Finding:** which-key.nvim is configured with groups but keymaps are commented out. Enabling the `<leader>?` keymap provides buffer-local keymap discovery, improving usability for new users.
- **Impact:** Perpend enables the `<leader>?` keymap to show buffer-local keymaps. This helps users discover available keybindings without memorizing them.
- **Conclusion:** which-key keymaps enabled. Decision documented in openspec change `which-key-enable`.
- **Date:** 2026-09-14

---

## N-017: UI consistency — colorscheme switching

- **Technology:** kanagawa.nvim, catppuccin.nvim, tokyonight.nvim
- **Version Investigated:** Current colorscheme plugins
- **Perpend Version:** — (adopted)
- **Source:** Colorscheme plugin documentation and best practices
- **Finding:** Multiple colorschemes are available but not configured consistently. Adding proper configuration and a colorscheme switcher improves user experience and allows easy theme switching.
- **Impact:** Perpend adds colorscheme configuration for all themes and a `<leader>uc` keymap to cycle through them. This provides visual feedback and improves discoverability.
- **Conclusion:** UI consistency adopted with colorscheme switcher. Decision documented in openspec change `ui-consistency`.
- **Date:** 2026-09-14

---

## N-018: nvim-treesitter `main` does not enable highlighting

- **Technology:** nvim-treesitter
- **Version Investigated:** `main` branch (commit `a2f69447` per `lazy-lock.json`)
- **Perpend Version:** same
- **Source:** Official repository `nvim-treesitter/nvim-treesitter` README; Neovim `:help treesitter` (`vim.treesitter.start()`)
- **Finding:** The `main` rewrite installs parsers and ships queries but does not enable Treesitter features automatically. Highlighting is started by the consumer — either an ftplugin or a `FileType` autocommand calling `vim.treesitter.start()`. Neovim core only does this for a small number of filetypes (for example Lua).
- **Impact:** Without an explicit consumer, JavaScript, TypeScript, HTML, CSS, JSON, YAML, Markdown, and shell fall back to regex syntax. Perpend now starts highlighting from a `FileType` autocommand in `config/autocmds.lua`, wrapped in `pcall` so filetypes without a parser stay quiet.
- **Conclusion:** Highlighting remains a consumer responsibility per `ADR-003`; the provider (`config/treesitter.lua`) continues to own parsers only.
- **Date:** 2026-10-29

---

## N-019: lazy.nvim evaluates `keys` when it loads the spec

- **Technology:** lazy.nvim
- **Version Investigated:** `main` commit `85c7ff37` per `lazy-lock.json`
- **Perpend Version:** same
- **Source:** `lazy/core/plugin.lua` and `lazy/core/loader.lua` in the official repository; observed startup failure
- **Finding:** lazy.nvim reads each spec's `keys` table while loading plugin specifications at startup, so any module required at the top of a keymaps file is loaded immediately. Requiring `telescope.builtin` at module scope defeated Telescope's lazy-loading and produced a `loop or previous error loading module 'keymaps.find.telescope'` failure.
- **Impact:** Perpend requires plugin modules inside the keymap callbacks instead of at file scope. The same rule applies to any lazy-loaded plugin whose mappings are returned through `keys`.
- **Conclusion:** Keep plugin requires inside callbacks for lazy-loaded plugins; this preserves startup cost and avoids module-loading cycles.
- **Date:** 2026-10-29

---

## N-020: nvim-ts-autotag setup API and `opts` contract

- **Technology:** nvim-ts-autotag
- **Version Investigated:** `main` commit `d7220b55` per `lazy-lock.json`
- **Perpend Version:** same
- **Source:** Official repository `windwp/nvim-ts-autotag` README
- **Finding:** The current setup call is `require("nvim-ts-autotag").setup({ opts = { ... } })`. The options (`enable_close`, `enable_rename`, `enable_close_on_slash`) live in a nested `opts` table; `per_filetype` overrides are optional.
- **Impact:** Perpend's `config/autotag.lua` returns `{ opts = { ... } }` so the Lazy `opts` field passes the nested table the plugin expects. The earlier file returned nothing, which silently disabled the contract.
- **Conclusion:** Keep the nested `opts` table and state the defaults explicitly so behavior is reviewable.
- **Date:** 2026-10-29

---

## N-021: Neovim 0.12 default LSP keymaps

- **Technology:** Neovim native LSP
- **Version Investigated:** Neovim 0.12.2
- **Perpend Version:** same
- **Source:** `:help lsp-defaults` and `runtime/doc/news.txt` in Neovim `v0.12.2`
- **Finding:** Neovim 0.12 creates the `gr` LSP prefix unconditionally: `gra` (code action), `gri` (implementation), `grn` (rename), `grr` (references), `grt` (type definition), `grx` (codelens). `gO` maps to document symbols. `K` is mapped to hover unless `keywordprg` is customized or a custom `K` keymap exists.
- **Impact:** Perpend previously defined `gr`, `gi`, and `gt`, which shadowed core behavior (`gi` insert-at-last-position, `gt` next tabpage, and the native `gr*` prefix). Those overrides were removed. The explicit `K` mapping was also removed because it would suppress Neovim's buffer-local hover mapping. `gd` and `gD` remain because Neovim has no default LSP equivalent, and `<leader>lr` / `<leader>la` provide discoverable aliases without shadowing.
- **Conclusion:** Prefer Neovim defaults for LSP navigation; add leader aliases only where they improve discoverability.
- **Date:** 2026-10-29

---

## N-022: TypeScript language server — `vtsls` vs `ts_ls` vs `tsc`

- **Technology:** TypeScript language servers (`vtsls`, `typescript-language-server`/`ts_ls`, `tsc --lsp`)
- **Version Investigated:** `vtsls` current npm release; `typescript-language-server` current; TypeScript 7.0.2; Neovim 0.12.6; `nvim-lspconfig` commit `4b2b045b`
- **Perpend Version:** — (adopted `vtsls`)
- **Source:** `yioneko/vtsls` and `typescript-language-server/typescript-language-server` READMEs; Microsoft TypeScript 7 announcement; `nvim-lspconfig` server configs for `vtsls`, `ts_ls`, and `vue_ls`; local headless verification
- **Finding:**
  - `vtsls` is a community project by `yioneko` that wraps Microsoft's VS Code TypeScript extension (`extensions/typescript-language-features`). Its README calls it a "best-effort product" that may be "not as reliable as other functionally identical alternatives."
  - `typescript-language-server` (`ts_ls`) is also community-maintained and states it is "not directly associated with Microsoft."
  - `tsc` is Microsoft's official TypeScript 7 language server (`tsc --lsp --stdio`), supported by `nvim-lspconfig`'s `tsc` config. It was verified locally: it attaches and exposes completion, hover, rename, code actions, inlay hints, semantic tokens, formatting, definition, and references.
  - TypeScript 7 has no stable programmatic API, so Vue, Svelte, Astro, MDX, and Angular editor workflows still need TypeScript 6. `nvim-lspconfig`'s `vue_ls` forwards TypeScript requests only to `ts_ls`, `vtsls`, or `typescript-tools` — not `tsc`.
  - Neovim ecosystem default: LazyVim uses `vtsls` and offers `tsc` as a newer extra.
- **Impact:** Perpend enables `vtsls` for TypeScript/TSX. The LSP choice does not affect compilation (`tsc` remains the compiler) or formatting (`conform.nvim`). Framework servers are deferred to Phase IV (see `docs/handbook/roadmap.md`).
- **Conclusion:** Keep `vtsls` as the default because it is the only TypeScript client `vue_ls` can use today, and Perpend's goal is to handle any JS framework. Document `tsc` as an opt-in for plain TypeScript/React projects. Revisit if `vtsls` becomes unmaintained or a TypeScript release restores embedded-language support.
- **Date:** 2026-11-14

---

## N-023: Telescope configuration — `opts` contract and fzf-native under lazy.nvim

- **Technology:** telescope.nvim, telescope-fzf-native.nvim, lazy.nvim
- **Version Investigated:** telescope.nvim `v0.2.2` (`5255aa27`), telescope-fzf-native.nvim `main` (last push 2026-05-06), lazy.nvim `main` (`306a0552`), Neovim 0.12.6 (LuaJIT)
- **Perpend Version:** Neovim 0.12.2–0.12.6 with the same plugin commits
- **Source:** telescope.nvim `README.md` at `v0.2.2` and on `master`, telescope-fzf-native.nvim `README.md`, lazy.nvim plugin-spec documentation, and headless verification against the installed plugins
- **Finding:**
  - The `README.md` shipped with `v0.2.2` requires Neovim > 0.10.4 compiled with LuaJIT; `master` raises that floor to >= 0.11.7. No Neovim 0.12-specific setup API exists: `require("telescope").setup(opts)` remains the entry point and only forwards `defaults`, `pickers`, and `extensions` to `telescope.config`.
  - lazy.nvim treats `opts` as implying the default `config`, which calls `require(MAIN).setup(opts)`. A hand-written `config` replaces that default, so `setup(opts)` must then be called manually — mixing both paths invites double setup with divergent tables.
  - The previous `opts = {}` made lazy.nvim call `setup({})`, leaving `config/telescope.lua` unread: `telescope.config.values.mappings.i` stayed empty. Passing the module instead (`opts = require("config.telescope")`) yields `<C-j>`/`<C-k>` = `move_selection_next`/`move_selection_previous`, verified after loading the spec through `require("lazy").load()`.
  - telescope-fzf-native.nvim is optional and must be compiled at install time with `make` or CMake; upstream ships no binaries. `require("telescope").load_extension("fzf")` raises `'fzf' extension doesn't exist or isn't installed` when the dependency is absent, and the `extensions.fzf` table passed to `setup()` is inert until the extension is loaded.
  - `:Telescope` is created in the plugin's own `plugin/telescope.lua`, so it exists only after the plugin loads. With the spec lazy-loaded through `keys` alone, the snacks dashboard actions (`:Telescope find_files`, `:Telescope oldfiles`, `:Telescope live_grep`, `:Telescope buffers`) failed on a fresh session with `E492: Not an editor command: Telescope find_files`; pressing `<leader>ff` once made them work.
  - Telescope's `:checkhealth` passes on this machine with plenary, ripgrep 15.2.0, and fd 10.5.0 detected; `find_files` opens and lists results on Neovim 0.12.6.
- **Impact:** Perpend wires the existing `config/telescope.lua` through `opts`, adds `cmd = "Telescope"` so the dashboard's ex-command actions work on a fresh session, and keeps the optional fzf-native sorter commented out with its reason. Enabling it would add a `make` + C compiler requirement to every install, conflicting with the portable install workflow; if it is enabled later, it needs `build = "make"` plus a `pcall`-guarded `load_extension("fzf")` so a missing build degrades to the Lua sorter instead of erroring on every picker.
- **Conclusion:** Telescope is required by `keymaps/find/telescope.lua` (the only picker in Perpend) and is still maintained. Configure it through `opts`, not a hand-written `config` that re-calls `setup()`. Revisit fzf-native only if fuzzy-match throughput becomes a measured problem. Supersedes the telescope example in N-006.
- **Date:** 2026-11-16

---

## N-024: Framework language servers — Vue, Svelte, Astro, and MDX

- **Technology:** `vue_ls`, `svelte`, `astro`, `mdx_analyzer`, `vtsls`, Neovim native LSP config resolution
- **Version Investigated:** Neovim 0.12.6; `nvim-lspconfig` `05588aab`; `@vue/language-server` 3.3.14; `svelte-language-server` 0.18.6; `@astrojs/language-server` 2.17.3; `@mdx-js/language-server` 0.6.4; `@vtsls/language-server` 0.3.0
- **Perpend Version:** — (Phase IV implementation)
- **Source:** `nvim-lspconfig` server configs for `vue_ls`, `vtsls`, `svelte`, `astro`, and `mdx_analyzer`; `vuejs/language-tools` Neovim wiki; `yioneko/vtsls` README; `nvim-treesitter` parser list; Neovim runtime `vim/lsp.lua`; headless verification
- **Finding:**
  - `vue_ls` (Vue 3 by default) manages only HTML/CSS sections. Since Vue language tools 3.0 it no longer supports takeover mode: TypeScript requires `vtsls` plus `@vue/typescript-plugin` in `settings.vtsls.tsserver.globalPlugins`. The plugin `location` must be a real path; a workspace `node_modules/@vue/language-server` or the global npm package both work.
  - `nvim-lspconfig`'s `vtsls` filetypes omit `vue`; `mdx_analyzer` lists only `mdx`. Both need overriding.
  - Neovim merges every `lsp/<name>.lua` on `runtimepath` with `vim.tbl_deep_extend("force", ...)` and later entries win. The user config directory precedes plugin directories, so a local `lsp/vtsls.lua` loses overlapping keys to `nvim-lspconfig`'s copy. Verified with two temporary runtime directories: the later directory's `filetypes` won. `vim.lsp.config()` has the highest precedence and is the supported override path.
  - `svelte`, `astro`, `html`, and `cssls` define `cmd` as a function that prefers `<root>/node_modules/.bin`. A missing-server check that only calls `vim.fn.executable()` would report false negatives for workspace installs. `vue_ls` and `mdx_analyzer` use table commands, so a project-local copy there is not enough; the hint must only consult `node_modules/.bin` for function-based configs.
  - `Client.create()` binds `client.settings` to `config.settings` *before* `before_init` runs. Replacing `config.settings` inside `before_init` therefore leaves `client.settings` (what `workspace/configuration` reads) stale. The config must define a `settings` table up front and `before_init` must mutate it in place.
  - Neovim 0.12 does not detect `.mdx` (`vim.filetype.match({ filename = "test.mdx" })` returns `nil`). `conform.nvim` already maps the `markdown.mdx` filetype, so detection uses that name instead of `mdx`.
  - The Astro server requires a resolvable `typescript.tsdk`. TypeScript 7.x dropped `tsserverlibrary.js`, so a TS 7 global or workspace install breaks startup; pin TS `<= 6.x` or use the workspace's TS 6 until upstream supports 7.
  - `nvim-treesitter` marks the Svelte and Astro parsers unstable and has no MDX parser. Highlighting for these formats falls back to Neovim's defaults without erroring, because the existing `FileType` autocmd wraps `vim.treesitter.start` in `pcall`.
  - A missing server binary produces a generic spawn error from Neovim the first time a matching buffer opens. It names the command but not the package, and repeats for every attach attempt; the actionable install hint complements it rather than replacing it.
- **Impact:** Perpend enables the four framework servers, extends `vtsls` with the `vue` filetype and Vue plugin, extends `mdx_analyzer` with `markdown.mdx`, detects `.mdx` as `markdown.mdx`, and adds a one-time per-server install hint. Server overrides live in `config/lsp.lua` through `vim.lsp.config()`; `lsp/lua_ls.lua` remains a per-server file because it only adds non-conflicting keys.
- **Conclusion:** Native configuration stays viable for framework support without Mason. The remaining caveats are upstream constraints (Vue 2, Astro with TS 7) and are documented in the README rather than worked around in the configuration.
- **Date:** 2026-11-17

---

## N-025: Neovim 0.12 `:lsp` command hides nvim-lspconfig's `:LspInfo` and `:LspLog`

- **Technology:** Neovim `:lsp` command, `nvim-lspconfig` plugin helpers
- **Version Investigated:** Neovim 0.12.6; `nvim-lspconfig` `05588aab`
- **Perpend Version:** — (documentation correction)
- **Source:** Neovim `:help lsp-commands`; `nvim-lspconfig/plugin/lspconfig.lua` at the pinned commit; local `:verbose command` and `exists()` checks
- **Finding:**
  - Neovim 0.12 added a native `:lsp` command with `enable`, `disable`, `restart`, and `stop` subcommands.
  - `nvim-lspconfig`'s plugin file starts with `if vim.fn.exists(':lsp') == 2 then return end`. Since Neovim 0.12 satisfies that check, the plugin sets `vim.g.lspconfig = 1` and returns before creating its `:LspInfo` and `:LspLog` user commands.
  - Verified locally: `:verbose command LspInfo` and `:verbose command LspLog` both report no user-defined commands, and executing either raises `E492: Not an editor command`.
  - `:LspInfo` was only an alias for `:checkhealth vim.lsp`; the health view remains available directly. The log is available at `vim.lsp.log.get_filename()` (`~/.local/state/nvim/lsp.log` by default). Client inspection uses `vim.lsp.get_clients()`, and control uses `:lsp restart|stop`.
  - `nvim-lspconfig` still contributes its `lsp/` runtime directory, which holds the built-in server definitions Perpend relies on.
- **Impact:** Perpend documentation must not promise `:LspInfo`/`:LspLog`. `AGENTS.md`, `ADR-004`, and N-001 now point to `:checkhealth vim.lsp` and `vim.lsp.log.get_filename()`. No runtime change: LSP configuration and the framework servers are unaffected.
- **Conclusion:** Treat `:checkhealth vim.lsp` as the supported server overview on Neovim 0.12+, regardless of whether a future `nvim-lspconfig` revision restores the aliases. Revisit only if upstream reintroduces the commands without the `:lsp` guard.
- **Date:** 2026-11-17

---

## N-026: Bash language server and shellcheck ownership

- **Technology:** `bashls` (bash-language-server), `shellcheck`, `nvim-lint`, Neovim native LSP config resolution
- **Version Investigated:** Neovim 0.12.6; `nvim-lspconfig` `05588aab`; bash-language-server upstream `main` (not installed locally)
- **Perpend Version:** — (Phase IV implementation)
- **Source:** `nvim-lspconfig/lsp/bashls.lua` at the pinned commit; `bash-lsp/bash-language-server` README and `server/src/config.ts`; headless `vim.filetype.match` and `vim.lsp.config` checks
- **Finding:**
  - Neovim resolves `.sh` buffers to filetype `sh`, not `bash`. The pinned `bashls` config lists `filetypes = { "bash", "sh" }`, so one server covers both.
  - `bashls` uses a table `cmd` (`{ "bash-language-server", "start" }`). The existing missing-server hint therefore checks only `$PATH` for this server and correctly ignores `node_modules/.bin`.
  - Upstream installs with `npm install -g bash-language-server` and requires Node.js 20 or newer.
  - When `shellcheck` is on `$PATH`, `bashls` invokes it automatically (`bashIde.shellcheckPath` defaults to `"shellcheck"`). Perpend already runs `shellcheck` through `nvim-lint` for `sh` and `zsh`, so both paths would publish the same diagnostic.
  - Setting `bashIde.shellcheckPath = ""` disables the server's linting. `vim.lsp.config("bashls", ...)` deep-merges with the plugin definition: verified headlessly that `cmd`, `filetypes`, and `globPattern` survive the partial override.
  - `bashls` also supports `shfmt` for formatting when it is installed. Perpend leaves shell formatting out of this change; no conform entry was added.
  - A one-time toast inherits the global 3-second notifier timeout from `lua/plugins/dashboard.lua` and is easy to miss. snacks.nvim accepts a per-notification `timeout`, so Perpend raises this hint to 10 seconds and mirrors it in a temporary statusline segment that clears after the same duration.
- **Impact:** Perpend enables `bashls` and adds it to the `servers` table, so shell buffers get completion, hover, navigation, rename, and workspace symbols, and a missing binary produces the one-time install hint in a notification and the statusline. The `bashIde.shellcheckPath = ""` override keeps `nvim-lint` as the single shellcheck owner.
- **Conclusion:** The shell server follows ADR-004 like every other server: installed on `$PATH`, enabled with `vim.lsp.enable()`, and extended with `vim.lsp.config()` only where the built-in definition needs a Perpend-specific override. Shell formatting remains a separate, optional concern.
- **Date:** 2026-11-28

---

## N-027: Versioning and release notes

- **Technology:** Semantic Versioning, Keep a Changelog, Git tags, GitHub Releases
- **Version Investigated:** Semantic Versioning 2.0.0; Keep a Changelog 1.1.0
- **Perpend Version:** — (Phase IV implementation)
- **Source:** [semver.org](https://semver.org/spec/v2.0.0.html) specification; [keepachangelog.com](https://keepachangelog.com/en/1.1.0/); Git and GitHub release documentation
- **Finding:**
  - Semantic Versioning requires a declared public API. For Perpend, that surface is the keymaps, configuration options, user commands, and installer behavior rather than a Lua library API.
  - `0.y.z` is initial development, where anything may change. The SemVer FAQ recommends starting at `0.1.0`, and `1.0.0` marks the point where the public API is considered stable.
  - A `v` prefix is a Git tag convention, not part of the SemVer string. `v0.1.0` is a tag name; `0.1.0` is the version.
  - Keep a Changelog recommends an `Unreleased` section that is moved into a dated release heading, ISO 8601 dates, and explicit `Added`/`Changed`/`Deprecated`/`Removed`/`Fixed`/`Security` groups. It warns against using commit logs as changelogs and asks maintainers to list deprecations, removals, and breaking changes.
  - GitHub Releases turn a tag into rich notes, but the result is not portable outside GitHub. A repository `CHANGELOG.md` stays discoverable in a clone and can be read without a network request.
  - Annotated tags record a tagger, date, and message, which makes them more useful as release references than lightweight tags.
- **Impact:** Perpend records its version in `VERSION`, tags releases from `main` as `vX.Y.Z`, keeps `CHANGELOG.md` in Keep a Changelog form, and lets `install.sh`/`update.sh` select a tag through `REPO_REF`. `:PerpendVersion` exposes the installed version.
- **Conclusion:** Semantic Versioning 2.0.0 with Keep a Changelog 1.1.0 fits a configuration distribution: it is tool-free, Git-native, and gives users a stable reference. The decision is recorded in `ADR-006`.
- **Date:** 2026-11-30

---

## N-028: Markdown, JSON, and filetype coverage

- **Technology:** `marksman`, `markdown-oxide`, `vscode-json-language-server`, Neovim filetype detection
- **Version Investigated:** `marksman` 20260208; `markdown-oxide` 0.25.12; `nvim-lspconfig` pinned revision; Neovim 0.12.6
- **Perpend Version:** — (post-`0.1.0` development)
- **Source:** `nvim-lspconfig` configs for `marksman`, `jsonls`, `html`, `cssls`, and `mdx_analyzer`; Neovim 0.12 filetype detection; `:checkhealth vim.lsp`; marksman and markdown-oxide documentation
- **Finding:**
  - Neovim 0.12 has no `mdx` filetype. Perpend maps `.mdx` to `markdown.mdx` in `config/autocmds.lua`, so the `mdx` entry in the `mdx_analyzer` filetype list never matched a buffer; declaring it only produced `Unknown filetype 'mdx'` in `:checkhealth vim.lsp`.
  - `markdown` is a native Neovim filetype, so `.md` already had highlighting (Treesitter) and formatting (`conform` → `prettierd`). The missing piece was a language server.
  - `nvim-lspconfig`'s `marksman` config declares `{ "markdown", "markdown.mdx" }`. Left alone, `marksman` and `mdx_analyzer` would both attach to the same `.mdx` buffer and publish duplicate diagnostics.
  - `marksman` is distributed as a self-contained binary for Linux, macOS, and Windows and is packaged in Arch `extra`. `markdown-oxide` is also packaged, but targets personal-knowledge workflows (backlinks, daily notes) rather than document navigation and diagnostics.
  - `html` declares only `html`, and `cssls` declares only `css`, `scss`, and `less`. Neovim reports `xhtml` and `sass` as distinct filetypes, so those buffers received no server — and because the missing-binary hint reads `config.filetypes`, they received no hint either.
  - `vscode-json-language-server` ships in the same npm package as the HTML and CSS servers, so enabling JSON required no additional dependency. Without a schema catalog it validates syntax and structure but not against a schema.
- **Impact:** `config/lsp.lua` adds `marksman` and `jsonls` to the `servers` table, narrows `marksman` to `markdown`, extends `html` with `xhtml` and `cssls` with `sass`, and drops the nonexistent `mdx` filetype. The README server table and `AGENTS.md` reflect the new set.
- **Conclusion:** A server's filetype list is part of the missing-binary contract: a buffer whose filetype is not declared never attaches, so the hint never fires. Overrides and the `servers` table have to be kept in sync, and filetype lists should be verified against what Neovim actually reports rather than assumed from the file extension.
- **Date:** 2026-12-02

---

# MAINTAINING THIS CHAPTER

New findings should be appended with a new `N-NNN` number following the format above. When later research corrects an earlier finding, preserve the original note, clearly mark the newer information, and record the relevant version or date. Do not let obsolete knowledge appear as current guidance (`agent-guide.md` section 3.8).