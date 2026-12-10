# Perpend Process

> **Establish the reference. Build with intention. Leave the workshop better than you found it.**

This is Perpend's operating process: how work moves from request to release, what the project is,
and the judgment calls a reviewer owns. It is not a style guide. It is a sequence of artifacts and
stop points.

The executable checks live in `harness/gates/`; `AGENTS.md` is the short entry point that points
here. Annotated exemplars of the standard live in `harness/exemplars/`.

---

# PROTOCOL

## Tiers

Classify the change before starting. The tier decides how much process it earns.

| Tier | Examples | Required |
| ---- | -------- | -------- |
| **S** | typo, formatting, dead config, single-doc fix | no change set; run formatter and smoke if Lua changes |
| **M** | behavior change in one subsystem, bug fix, new plugin option, tooling | OpenSpec change set + verification + docs |
| **L** | new runtime subsystem, dependency, architecture, phase completion, release process | M + ADR + explicit human sign-off |

If unsure between two tiers, choose the higher one and ask.

## The eight stages

1. **Context.** Read the roadmap, the active phase, the principles, and the ADRs that constrain the
   area. Exit when you can answer the context check: phase, objective, principles, ADRs, current
   implementation, files likely affected, verified constraints, unknowns, next step.

2. **Recon.** Inspect the implementation first and current upstream documentation second.
   Memory is a hypothesis, not evidence. Exit when the behavior is reproduced or the API is verified.

3. **Record.** Findings go to a numbered research note; decisions go to an ADR. Never mix them.
   Exit when a future reader can retrace the evidence.

4. **Specify.** M/L only: proposal (Why, What Changes, Non-goals, Impact, Principles) → design
   (Current State, Solution, Alternatives Considered, Risks, Testing Strategy) → tasks (≤2 h chunks,
   including verification and documentation). Exit when the non-goals are explicit.

5. **Implement small.** Fix the cause, not the symptom. Prefer deletion to preservation.
   Exit when the diff contains only what the problem requires.

6. **Verify.** Run the smoke test, add headless assertions for the bug class, and check real projects
   where behavior is environmental. Exit when you can name what a regression would fail.

7. **Document in the same commit.** A behavior change moves README, AGENTS.md, handbook, and roadmap
   with it. Exit when no document describes the old behavior.

8. **Commit and integrate.** `type(scope): imperative`. The body states the previous failure mode and
   why the new behavior is correct, with N-/ADR/URL references. Feature work integrates on `dev`;
   `main` is release-only. Exit when the commit is independently reviewable.

## Stop and ask

Stop instead of guessing when:

- two authoritative sources conflict;
- the roadmap and the implementation disagree;
- an ADR conflicts with the request;
- a foundational document would change;
- project history cannot be verified;
- external documentation is contradictory;
- version compatibility is uncertain;
- the task forces a materially different architecture.

Say which source conflicts and what you could not verify. An unanswered question is cheaper than an
invented answer.

## Anti-patterns

- Reading the docs instead of the code, or the code instead of the docs.
- A change set written after the implementation to justify it.
- One large commit that mixes behavior, refactor, and formatting.
- `Docs: none` when the behavior is user-visible.
- Extending scope because an adjacent improvement is visible.

---

# REVIEW

> Reject the change, not the author.

Run this before declaring work complete, and when reviewing a diff produced by another agent.
The gates in `harness/gates/` enforce the mechanical rules. The items below are the judgment calls a
human still owns.

## Reject if

1. **Behavior changed without a record.** A behavior change with no change set, no ADR, and no
   research note cannot be traced. Ask which artifact authorized it.

2. **Docs lag the code.** If the commit changes what a user or maintainer observes, the describing
   document must change in the same commit. `Docs: none` is valid only when nothing observable changed.

3. **Scope is larger than the problem.** Unrelated files, drive-by reformatting, or a second fix
   smuggled into the diff. Split it.

4. **Dead weight is preserved or unexplained.** Disabled config stays only with a reason. A no-op
   config file is deleted, not kept.

5. **A dependency arrives without a case.** Name the problem it solves and why the existing tools
   cannot. "Popular" is not a case.

6. **Portability is assumed.** Hardcoded absolute paths, a shell or binary that may not exist, or
   behavior verified on only one platform. State the platforms tested.

7. **The commit explains what, not why.** The body should describe the previous failure mode and the
   reasoning. A restatement of the diff is noise.

8. **A testable bug class has no test.** If a regression could be caught by the smoke test or a
   headless assertion, add it in the same commit.

9. **History is asserted, not shown.** No claim that something was decided, tried, or abandoned
   without a verifiable artifact. Say "I could not verify this."

## The five questions

1. What problem does this solve, and was it reproduced?
2. What is the smallest change that solves it?
3. What was verified, and what would catch a regression?
4. What did the author change their mind about, and is that recorded?
5. Could the next reader explain this without asking?

The mechanical gates live in `harness/gates/`. Judgment review runs through `/review-pr`
(`.opencode/agents/reviewer.md`): it is read-only and report-only. Non-cosmetic findings are recorded
in `docs/journal/`, one file per pull request, using `docs/journal/TEMPLATE.md`;
`scripts/check-journal.sh` validates their shape in CI. The journal is a record, not a gate.

The CI range check (`harness/gates/ci.sh`) starts at the commit that introduced the gates. A
promotion that crosses that point therefore does not retroactively judge commits written before the
rules existed; every commit at or after the introduction is still checked.

---

# PROJECT FACTS

Facts about Perpend that the protocol depends on. If this section and the implementation disagree,
the implementation wins — and the disagreement is a bug to fix.

## Identity

- **Project:** Perpend (previously named "NVCode")
- **Purpose:** a minimal Neovim distribution and a software-engineering learning project.
- **Neovim:** 0.12+ (tested on 0.12.6)
- **Plugin manager:** lazy.nvim (bootstrapped in `lua/config/lazy.lua`)
- **Config location:** `~/.config/nvim/`
- **No Mason** — LSP servers installed manually on `$PATH`, configured via native `vim.lsp.enable()`
- **Phases:** I — Foundation (complete), II — Developer Productivity (complete),
  III — User Experience (complete), IV — Release & Distribution (current),
  V — Continuous Evolution.

The roadmap in `docs/handbook/roadmap.md` is authoritative for phase scope. Never create a competing
roadmap, and never promote an idea into it without explicit human agreement.

## Architecture

Every plugin follows a **3-file pattern applied as-needed**:

| File | Purpose | Required? |
| ---- | ------- | --------- |
| `lua/plugins/<name>.lua` | Plugin declaration — source, version, deps, events, opts, config, keys | Always |
| `lua/config/<name>.lua` | Setup options — returned table consumed by `opts` or `config()` | Only if the plugin needs options |
| `lua/keymaps/<name>.lua` | Key mappings — returned table for `keys`, or function for `on_attach` | Only if the plugin has keymaps |

Create config/keymaps files only when the plugin actually needs them. For example, `mini.pairs` has no
keymaps file (handled internally) and no config file (uses defaults).

Disabled config is left in place as commented-out lines with the reason (see telescope and startup).

## Entry Point

`init.lua` loads `config.lazy`, which:

1. Sets `vim.g.node_host_prog`, bootstraps lazy.nvim, then loads `config.options`, `keymaps`,
   `config.autocmds`, `config.diagnostics`
2. Calls `require("lazy").setup("plugins")`
3. LSP servers are enabled via the `nvim-lspconfig` plugin (`lazy = false`), which loads
   `config/lsp.lua` and iterates with `pcall(vim.lsp.enable, ...)`

## Plugins

| Plugin | Keymaps | Config | Notes |
| ------ | ------- | ------ | ----- |
| blink.cmp | — | `config/blink.lua` | Completion engine, V1 stable (`version = "1.*"`), `keys` not set (blink handles bindings internally) |
| conform.nvim | `keymaps/code/conform.lua` | `config/conform.lua` | Formatter, format on save, `<leader>cf` to format |
| gitsigns.nvim | `keymaps/git/gitsigns.lua` (on_attach) | `config/gitsigns.lua` | `lazy = false`, v2.0 on_attach pattern |
| telescope.nvim | `keymaps/find/telescope.lua` | `config/telescope.lua` | `opts` applies `<C-j>`/`<C-k>`; `cmd = "Telescope"` serves dashboard actions; fzf sorter disabled |
| neo-tree.nvim | `keymaps/explorer/neo-tree.lua` | — | `<leader>e` toggle, `<leader>E` focus; runs on upstream defaults (no config file) |
| which-key.nvim | `keymaps/which-key.lua` | `config/which-key.lua` | v3 spec format; `<leader>?` shows buffer-local keymaps |
| nvim-treesitter | — | `config/treesitter.lua` | New setup + install API (no `configs.setup()`) |
| nvim-treesitter-textobjects | `keymaps/language/textobjects.lua` | — | Select/move via treesitter queries, `vim.g.no_plugin_maps = true` |
| nvim-ts-autotag | — | `config/autotag.lua` | New standalone setup API (opts nested) |
| lualine.nvim | — | `config/lualine.lua` | Statusline with explicit sections; separators deliberately empty (no Nerd Font glyphs) |
| kanagawa.nvim | — | `config/kanagawa.lua` | Active colorscheme (dragon), `lazy = false`, `priority = 1000` |
| smear-cursor.nvim | — | `config/smear-cursor.lua` | Cursor animation |
| snacks.nvim | — | — | Dashboard + notifier (inline config in plugin spec), `lazy = false`, `priority = 1000` |
| vim-fugitive | `keymaps/git/fugitive.lua` | — | Git, cmd-triggered (`Git`, `G`, `Gwrite`, ...) + `<leader>gS` |
| nvim-highlight-colors | — | `config/highlight-colors.lua` | Color value highlighting |
| catppuccin.nvim | — | — | Available for switching (`lazy = false`, `priority = 1000`) |
| tokyonight.nvim | — | — | Available for switching (`lazy = false`, `priority = 1000`) |
| mini.pairs | — | — | Auto-pairs, `nvim-mini/mini.pairs`, event-triggered, uses defaults |
| nvim-lint | `keymaps/code/nvim-lint.lua` | `config/nvim-lint.lua` | Linter, triggers on BufWritePost/InsertLeave, all calls wrapped in pcall |
| nvim-lspconfig | — | `config/lsp.lua` | `lazy = false`, native `vim.lsp.enable()` + `vim.lsp.config()` overrides; per-server configs in `lsp/*.lua` |
| lsp-file-operations | — | — | Depends on plenary.nvim and neo-tree.nvim |
| diagnostics (global) | `keymaps/diagnostics/init.lua` | `config/diagnostics.lua` | `[d`/`]d` navigation, `<leader>df` float, `<leader>dl` loclist |
| defaults (global) | `keymaps/defaults.lua` | `config/options.lua` | Window nav, save/close, search, splits |
| LSP (global) | `keymaps/language/lsp.lua` | — | gd, gD, `<leader>lr` rename, `<leader>la` code action; Neovim 0.12 `gr*` and `K` defaults preserved |

## LSP Configuration

`nvim-lspconfig` is installed as a plugin (`lazy = false`) for its built-in `lsp/` server definitions,
but server enabling and configuration uses Neovim's native LSP API.

On Neovim 0.12+, the pinned `nvim-lspconfig` skips defining `:LspInfo`/`:LspLog` because Neovim
provides the native `:lsp` command. Use `:checkhealth vim.lsp` for the server overview and
`vim.lsp.log.get_filename()` for the log (N-025).

One config file per server in `lsp/` — loaded by Neovim's native LSP system on `vim.lsp.enable()`:

| File | Server | Source |
| ---- | ------ | ------ |
| `lsp/lua_ls.lua` | Lua | `lua-language-server` |

The remaining servers (`bashls`, `vtsls`, `html`, `cssls`, `jsonls`, `vue_ls`, `svelte`, `astro`,
`mdx_analyzer`, `marksman`) use nvim-lspconfig's built-in configs. Keys that nvim-lspconfig already
defines — the `vue` filetype for `vtsls`, `xhtml` for `html`, `sass` for `cssls`, `markdown.mdx` for
`mdx_analyzer`, and `markdown.mdx` for `marksman` — are overridden with `vim.lsp.config()` in
`config/lsp.lua`. A local `lsp/<name>.lua` merges _before_ plugin runtime files, so it would lose
those keys (N-024).

| Server | Binary | Notes |
| ------ | ------ | ----- |
| `lua_ls` | `lua-language-server` | Lua |
| `bashls` | `bash-language-server` | Bash/Shell (`sh` and `bash`) |
| `vtsls` | `vtsls` | TypeScript/TSX and Vue (with `@vue/typescript-plugin`) |
| `html` | `vscode-html-language-server` | HTML and XHTML |
| `cssls` | `vscode-css-language-server` | CSS/SCSS/Less/Sass |
| `jsonls` | `vscode-json-language-server` | JSON/JSONC; no schema catalog is bundled |
| `vue_ls` | `vue-language-server` | Vue SFC HTML/CSS sections |
| `svelte` | `svelteserver` | Svelte |
| `astro` | `astro-ls` | Astro; needs TypeScript `<= 6.x` |
| `mdx_analyzer` | `mdx-language-server` | MDX (`markdown.mdx`) |
| `marksman` | `marksman` | Markdown (`markdown` only; MDX belongs to `mdx_analyzer`) |

The same table drives a one-time `FileType` hint that names the missing binary and its install command.
The hint checks the project's `node_modules/.bin` as well as `$PATH`, and appears in a notification and
briefly in the statusline.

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

**`lua/keymaps/language/lsp.lua`:** gd, gD, `<leader>lr` rename, `<leader>la` code actions.
Neovim 0.12's default `K`, `gra`, `gri`, `grn`, `grr`, `grt`, and `grx` are intentionally left untouched.

**`lua/keymaps/ui.lua`:**

- `<leader>uc` = Cycle colorscheme
- `<leader>us` = Show current colorscheme

**Which-key groups** (`config/which-key.lua`): `<leader>g` Git, `<leader>l` Language, `<leader>f` Find,
`<leader>c` Code, `<leader>u` UI. Empty groups are added only when their feature exists.

## Important Conventions

- **Branching**: `main` is release-only and branch-protected; every change lands on `dev` through
  short-lived `feature/`/`fix/`/`docs/` branches. Releases are promoted by fast-forwarding `main` to
  `dev` (ADR-007)
- **Never add mason.nvim, mason-lspconfig.nvim** — servers on `$PATH` only
- **LSP**: Use `vim.lsp.enable()` + `vim.lsp.config()`, NOT `require("lspconfig").X.setup()`
- **nvim-lspconfig**: Installed for its built-in `lsp/` server definitions only. On Neovim 0.12+, the
  pinned revision does not define `:LspInfo`/`:LspLog`; use `:checkhealth vim.lsp` (N-025).
  Per-server configs in `lsp/*.lua` are consumed natively by Neovim 0.12+
- **Gitsigns**: `lazy = false` (must load at startup), keymaps via `on_attach`
- **Treesitter**: Uses the new `nvim-treesitter/nvim-treesitter` with `setup()` + `install()` API (no
  `configs.setup()`). Highlighting is a consumer responsibility: `config/autocmds.lua` calls
  `pcall(vim.treesitter.start, 0)` on `FileType` (ADR-003, N-018)
- **nvim-ts-autotag**: Uses new standalone setup with nested `opts` key
- **lualine**: `theme = "auto"` (auto-detects colorscheme)
- **lsp-file-operations**: Must list neo-tree as dependency for correct loading order
- **vim-fugitive**: cmd-triggered, lazyloaded via keys
- **vim-oscyank**: REMOVED (Neovim 0.10+ has native OSC52)
- **blink.cmp**: `keys` field NOT set — blink handles keybindings internally via `keymap.preset`;
  setting `keys` breaks lazy loading
- **nvim-lint**: Uses `pcall(lint.try_lint)` in autocmds to prevent missing linters from crashing other
  plugins — triggers on BufWritePost/InsertLeave
- **Shell**: `&shell` keeps Neovim's default (`$SHELL`, or `sh` when unset) so `:!` and `:terminal` use
  the user's shell; `lua/config/options.lua` falls back to `exepath("bash")` (then `sh`) only when the
  configured shell is not executable. Never hardcode an absolute shell path
- **Keymaps**: every mapping includes a descriptive `desc` for discoverability and Which-key
  integration (ADR-001)
- **Dead config**: disabled/experimental config stays as commented-out lines with an explanatory note
  (telescope fzf sorter, startup declaration)
- **Decisions**: significant architectural decisions go in `docs/adr/`; engineering rationale in the
  Handbook; research findings in `docs/handbook/research-notes.md`
- **Node.js**: `vim.g.node_host_prog` set inline in `lua/config/lazy.lua` only when `exepath("node")`
  returns a path. `lua/config/nodejs.lua` exists but is not loaded by default
- **Lockfile**: `lazy-lock.json` is committed (ADR-005). Update plugins with `:Lazy update` and commit
  the lockfile with the related change
- **Releases**: semantic versioning with annotated `vX.Y.Z` tags from `main`, published manually from
  the GitHub UI (ADR-006, ADR-007). `VERSION` is the source of truth; update `CHANGELOG.md` and follow
  `docs/handbook/release-process.md`. `:PerpendVersion` reports the installed version
- **Lazy-loaded keymaps**: require plugin modules inside the keymap callbacks, never at file scope;
  lazy.nvim evaluates `keys` during spec loading (N-019)
- **Review**: `/review-pr` runs the read-only reviewer agent (`.opencode/agents/reviewer.md`).
  Non-cosmetic findings are recorded in `docs/journal/`, one file per pull request, using
  `docs/journal/TEMPLATE.md`; `scripts/check-journal.sh` validates their shape in CI. The journal is
  a record, not a gate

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
├── AGENTS.md                # agent spine
├── CONTRIBUTING.md          # contributor guide
├── harness/
│   ├── process.md           # this file: protocol, review rubric, project facts
│   ├── exemplars/           # annotated examples of the standard
│   └── gates/               # enforced checks
├── docs/
│   ├── adr/
│   ├── handbook/
│   └── journal/             # review findings, one file per PR
├── .opencode/               # reviewer agent and /review-pr command
├── .github/
│   ├── actions/setup-toolchain/
│   ├── ISSUE_TEMPLATE/
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/ci.yml
├── openspec/
│   ├── config.yaml
│   └── changes/
├── scripts/
│   ├── check-conventions.sh
│   ├── check-journal.sh
│   ├── install-hooks.sh
│   ├── smoke.sh
│   └── verify-release.sh
├── lsp/
│   └── lua_ls.lua
├── lua/
│   ├── config/
│   ├── keymaps/
│   └── plugins/
└── .githooks/               # local gate hooks
```

Root-level scratch files (`*.tsx`, `*.js`, `*.py`, `ripple.html`, `tsconfig.json`, etc.) are not part of
the config.
