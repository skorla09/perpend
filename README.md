# Perpend

> Establish the reference. Build with intention. Leave the workshop better than you found it.

Perpend is a Neovim distribution built as a software engineering learning project.

The editor is the medium. Engineering is the objective.

---

## Why Perpend Exists

Every project begins with a question.

Perpend began with this one:

> How difficult would it be to build a Neovim configuration that feels like a professional code editor?

As the project evolved, another question emerged:

> Can a Neovim configuration teach software engineering by the way it is built?

That question became the foundation of Perpend.

There are many excellent Neovim configurations. Many provide outstanding defaults, powerful workflows, and impressive collections of plugins. Perpend does not exist to compete with them. It exists to demonstrate a different idea:

That software can be engineered in a way that is intentionally understandable.

---

## What Makes It Different

- **Documentation is part of the product.** Every architectural decision is recorded. Every design choice has a rationale. The Handbook explains not only what Perpend does, but why it was built this way.

- **Clarity over features.** When clarity and convenience conflict, clarity wins. Every dependency must justify its place. Every component has one responsibility.

- **Architecture as communication.** The project is organized into independent layers — Configuration, Plugin Integration, Keymaps, and Documentation. A contributor should be able to browse the repository and develop an intuitive understanding before reading individual files.

---

## Architecture

```
Configuration       →  lua/config/
     ↓
Plugin Integration  →  lua/plugins/
     ↓
Keymaps             →  lua/keymaps/
     ↓
Documentation       →  docs/
```

Each layer depends on the ones beneath it while remaining responsible only for its own concerns. This separation reduces coupling and makes the project easier to maintain as it grows.

---

## Current Status

**Phase I — Foundation** is complete.

- Project architecture and layered organization
- Native LSP with servers on `$PATH` (no Mason)
- Treesitter provider subsystem
- Formatting (conform.nvim) and linting (nvim-lint)
- Diagnostics and Telescope navigation
- Keymap architecture with ADR documentation
- Perpend Handbook

**Phase II — Developer Productivity** is complete.

- Git integration (gitsigns.nvim + vim-fugitive)
- Integration patterns documented for terminal, session, debugging, task runners, and testing

**Phase III — User Experience** is complete.

- Dashboard via snacks.nvim (N-013)
- Enhanced statusline via lualine.nvim (N-014)
- Notification system with LSP progress reporting (N-015)
- Which-Key enabled for buffer-local keymap discovery (N-016)
- UI consistency through a colorscheme switcher (N-017)

**Phase IV — Release & Distribution** is current. The framework-aware language servers (Vue, Svelte, Astro, MDX) and the Bash server (N-024, N-026), plus the missing-server install hint, are implemented. `install.sh` and `update.sh` are available, `v0.1.0` is released, and semantic versioning with a documented release process and branching model is defined (ADR-006, ADR-007). Contributor onboarding is documented in [`CONTRIBUTING.md`](CONTRIBUTING.md), with issue and pull request templates. The next release will carry the accumulated changes.

---

## Requirements

### Required

- [Neovim](https://neovim.io) **0.12+**
- [git](https://git-scm.com/) 2.19+
- [tree-sitter-cli](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md) **0.26.1+**
- `tar` and `curl` (used by nvim-treesitter to fetch parsers)
- A C compiler (`cc`, `gcc`, or `clang`) to build Treesitter parsers

### Recommended

- [ripgrep](https://github.com/BurntSushi/ripgrep) — Telescope live grep
- [fd](https://github.com/sharkdp/fd) — Telescope file finder
- [Node.js](https://nodejs.org/) — required by some LSP servers and formatters
- A clipboard provider — `wl-copy`/`xclip`/`xsel` on Linux, `pbcopy` on macOS, or `clip.exe`/`powershell.exe` on WSL (set `g:clipboard`; see `:h clipboard-wsl`)

### LSP servers (on `$PATH`)

Perpend does not use Mason. Install these manually:

| Language   | Binary                        | Package                            |
| ---------- | ----------------------------- | ---------------------------------- |
| Lua        | `lua-language-server`         | platform package                   |
| Bash       | `bash-language-server`        | `bash-language-server`             |
| TypeScript | `vtsls`                       | `@vtsls/language-server`           |
| HTML       | `vscode-html-language-server` | `vscode-langservers-extracted`     |
| CSS        | `vscode-css-language-server`  | `vscode-langservers-extracted`     |
| JSON       | `vscode-json-language-server` | `vscode-langservers-extracted`     |
| Vue        | `vue-language-server`         | `@vue/language-server`             |
| Svelte     | `svelteserver`                | `svelte-language-server`           |
| Astro      | `astro-ls`                    | `@astrojs/language-server`         |
| MDX        | `mdx-language-server`         | `@mdx-js/language-server`          |
| Markdown   | `marksman`                    | platform package or release binary |

The Bash, Markdown, and framework servers are optional. When a matching file
opens and the binary cannot be found (on `$PATH`, or in `node_modules/.bin` for
configs that support project-local binaries), Perpend shows a one-time hint
with the install command in a notification and briefly in the statusline.

- Markdown files use `marksman`; `.mdx` files stay with `mdx_analyzer`. The
  built-in `marksman` config claims both, so Perpend narrows it to `markdown`.
- `html` also serves `.xhtml` buffers and `cssls` also serves `.sass`; the
  built-in configs omit those filetypes.
- JSON covers `json` and `jsonc`. Schema validation needs a schema catalog,
  which Perpend does not ship.
- Vue support needs `vtsls`; Perpend registers `@vue/typescript-plugin` when it
  can find the package locally or in the global npm root.
- Astro needs TypeScript `<= 6.x` (workspace or global). TypeScript 7 removed
  `tsserverlibrary.js`, so `typescript.tsdk` cannot resolve.
- MDX needs TypeScript in the project: `mdx_analyzer` resolves `tsdk` from the
  project root, so `.mdx` gets no server without `node_modules/typescript`.
- Treesitter parsers for Svelte and Astro are marked unstable upstream and MDX
  has no parser, so syntax highlighting for those formats falls back to
  Neovim's defaults.

#### When a server is installed but not found

Two environment problems account for almost every case:

- **A version manager isolates global packages.** `nvm`, `fnm`, `mise`, and
  `asdf` keep each Node version's global `node_modules` separate, so a server
  installed under one version disappears from `$PATH` when another version is
  active.
- **The npm global prefix is not on `$PATH`.** The binary exists, but neither
  your shell nor Neovim can see it. Neovim launched from a desktop launcher
  instead of a terminal can hit the same problem.

Diagnose with the lookups Perpend performs:

```bash
npm root -g
command -v vtsls
nvim --headless -c 'lua print(vim.fn.exepath("vtsls"))' -c q
```

If `npm root -g` changes when you switch Node versions, either install the
servers under the version you edit with, or pin one prefix so a single
installation serves every version:

```bash
npm config set prefix ~/.npm-global
```

Then put `~/.npm-global/bin` on `$PATH`. Vue has an extra condition:
`npm root -g` must resolve to the directory containing the
`@vue/language-server` package. Toolchains that install packages outside npm's
global root still place the server binary on `$PATH`, leaving the TypeScript
plugin unresolvable — Volta behaves this way. Vue templates keep working; Vue
TypeScript support silently does not.

### Formatters and linters (optional)

`stylua`, `prettierd`/`prettier`, `eslint_d`, and `shellcheck`. Perpend skips a missing formatter or linter without crashing.

Markdown linting is disabled by default: `markdownlint-cli2` is commented out in `lua/config/nvim-lint.lua`.

`shellcheck` is the single shell linter: `nvim-lint` runs it for `sh` and `zsh`, and `bashls`'s built-in shellcheck integration is disabled so the same diagnostic is not published twice.

### Supported platforms

Linux, macOS, and WSL. The installer is a bash script; native Windows is not supported.

---

## Getting Started

### Install (to try)

Run the install script. It validates the environment, backs up your existing config, and installs only the runtime files.

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/skorla09/perpend/main/install.sh)
```

Or clone and run manually:

```bash
git clone https://github.com/skorla09/perpend.git
cd perpend
bash install.sh --source .
```

The installer:

- refuses to run without Neovim 0.12+ (set `SKIP_NVIM_CHECK=1` to bypass the check),
- respects `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, and `NVIM_APPNAME`,
- installs to `$XDG_CONFIG_HOME/nvim` by default,
- installs from the current checkout with `--source DIR`,
- supports `--dry-run` to preview an install without changing the install directory,
- backs up an existing config directory or file to `<path>.bak.<timestamp>`,
- refuses to install when the config directory is a symlink (development setup),
- copies `lazy-lock.json` so plugin versions match the repository,
- copies `VERSION` and reports the installed version,
- warns about missing optional tools but does not install them.

Set `SKIP_BACKUP=1` to remove an existing config instead of backing it up.

### Update

Apply the latest runtime configuration to an existing installation:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/skorla09/perpend/main/update.sh)
```

From a local clone, pull first and update from that checkout:

```bash
git pull
bash update.sh --source .
```

The updater:

- refuses to run when no Perpend installation exists (use `install.sh` for a fresh install),
- backs up the existing config to `<path>.bak.<timestamp>`,
- replaces `init.lua`, `lua/`, `lsp/`, `lazy-lock.json`, and `VERSION`,
- leaves other files in the config directory untouched,
- supports `--dry-run` to preview changes without changing the install directory.

If you cloned the repository directly to `~/.config/nvim`, update it with `git pull` instead.

### Versioning

Perpend follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html) with annotated `v`-prefixed Git tags. `VERSION` records the installed version, `:PerpendVersion` prints it, and `CHANGELOG.md` lists notable changes (`ADR-006`).

`install.sh` and `update.sh` track `main` by default, and `main` carries releases only — a plain install or update always lands on the latest release. To install a specific release, set `REPO_REF`:

```bash
REPO_REF=v0.1.0 bash install.sh
REPO_REF=v0.1.0 bash update.sh
```

Development happens on `dev`. Set `REPO_REF=dev` to try the unreleased state; a later default `update.sh` returns you to the latest release.

Pinning is the supported way to hold a known state. Before `1.0.0`, minor releases may include breaking changes; read the changelog before upgrading. The branching model is recorded in `ADR-007`, and the procedure for cutting and verifying a release is in the [Release Process](docs/handbook/release-process.md) chapter.

### Clone (to contribute)

Clone the full repository, including documentation and architecture decision records, then work from `dev`:

```bash
git clone https://github.com/skorla09/perpend.git ~/.config/nvim
cd ~/.config/nvim
git switch dev
```

`main` is release-only and protected. All changes start from `dev` on a short-lived `feature/`, `fix/`, or `docs/` branch and merge back into `dev` (`ADR-007`).

`lazy-lock.json` is committed. Update plugins intentionally with `:Lazy update` and commit the lockfile with the related change (`ADR-005`).

### Developer setup (symlinked config)

If you work on Perpend itself, symlink the checkout instead of copying it. Edits are live and Git remains the source of truth:

```bash
mv ~/.config/nvim ~/.config/nvim.bak.$(date +%Y%m%d-%H%M%S)
ln -s ~/Projects/perpend ~/.config/nvim
```

With a symlinked config:

- edits in the repository take effect on the next Neovim launch;
- validate before reloading with `bash scripts/smoke.sh` and a headless `nvim` run;
- treat branch switches, `git stash`, and `git checkout -- .` as live-config edits;
- update with `git pull` rather than `update.sh`, which refuses symlinks by design;
- `install.sh` refuses to run against a symlink; it writes a standalone copy.

`install.sh` remains the user-facing installation path; the symlink is the maintainer workflow.

### First launch

Open Neovim and let lazy.nvim install the pinned plugins. Then run `:checkhealth` and `:Lazy` to confirm the setup.

---

## Key Workflows

Leader key is `<Space>`. Neovim 0.12's default LSP mappings are preserved.

### Navigation

| Key           | Action                          |
| ------------- | ------------------------------- |
| `<C-h/j/k/l>` | Move between windows            |
| `<leader>e`   | Toggle file explorer (neo-tree) |
| `<leader>E`   | Focus file explorer             |
| `<leader>ff`  | Find files (Telescope)          |
| `<leader>fr`  | Recent files                    |
| `<leader>fg`  | Live grep                       |
| `<leader>fb`  | Find buffers                    |
| `<leader>fc`  | Commands                        |
| `<leader>fh`  | Help tags                       |
| `<leader>fk`  | Keymaps                         |

### Editing

| Key          | Action                  |
| ------------ | ----------------------- |
| `<leader>h`  | Clear search highlight  |
| `<leader>w`  | Save file               |
| `<leader>q`  | Close window            |
| `<leader>x`  | Save and close          |
| `<leader>cf` | Format buffer (conform) |
| `<leader>cl` | Lint buffer (nvim-lint) |

### LSP

| Key          | Action                               |
| ------------ | ------------------------------------ |
| `gd`         | Go to definition                     |
| `gD`         | Go to declaration                    |
| `K`          | Hover documentation (Neovim default) |
| `gra`        | Code action (Neovim default)         |
| `gri`        | Implementation (Neovim default)      |
| `grn`        | Rename symbol (Neovim default)       |
| `grr`        | References (Neovim default)          |
| `grt`        | Type definition (Neovim default)     |
| `<leader>lr` | Rename symbol (alias)                |
| `<leader>la` | Code action (alias)                  |

### Diagnostics

| Key          | Action                     |
| ------------ | -------------------------- |
| `[d` / `]d`  | Previous / next diagnostic |
| `<leader>df` | Show line diagnostics      |
| `<leader>dl` | Diagnostics list           |

### Git

| Key          | Action                |
| ------------ | --------------------- |
| `<leader>gS` | Git status (fugitive) |
| `]h` / `[h`  | Next / previous hunk  |
| `<leader>gp` | Preview hunk          |
| `<leader>gs` | Stage hunk            |
| `<leader>gu` | Undo stage hunk       |
| `<leader>gr` | Reset hunk            |
| `<leader>gR` | Reset buffer          |
| `<leader>gb` | Toggle blame          |
| `<leader>gd` | Diff this             |

### UI

| Key          | Action                                |
| ------------ | ------------------------------------- |
| `<leader>?`  | Show buffer-local keymaps (which-key) |
| `<leader>uc` | Cycle colorscheme                     |
| `<leader>us` | Show current colorscheme              |
| `<leader>nd` | Dismiss notification                  |
| `<leader>nh` | Notification history                  |

---

## Project Structure

```
perpend/
├── init.lua                 # Entry point
├── lazy-lock.json           # Pinned plugin versions (committed)
├── VERSION                  # Current version
├── CHANGELOG.md             # Notable changes by release
├── stylua.toml              # Lua formatting (two-space indentation)
├── install.sh               # Installation script
├── update.sh                # Update script for existing installations
├── AGENTS.md                # Agent entry point
├── CONTRIBUTING.md          # Contributor guide
├── harness/
│   ├── process.md           # Process, review rubric, and Perpend facts
│   ├── exemplars/           # Annotated examples of the standard
│   └── gates/               # Enforced checks run by hooks and CI
├── .githooks/               # pre-commit and commit-msg gate wiring
├── lsp/
│   └── lua_ls.lua           # Per-server LSP config
├── lua/
│   ├── config/              # Editor behavior and plugin options
│   ├── keymaps/             # User interactions by workflow
│   └── plugins/             # Plugin declarations and lifecycle
├── docs/
│   ├── adr/                 # Architecture Decision Records
│   ├── handbook/            # Engineering companion
│   └── journal/             # Review findings and fixes
├── openspec/                # Spec-driven change records
├── .opencode/               # Reviewer agent and /review-pr command
├── .github/                 # CI, toolchain action, issue and PR templates
└── scripts/
    ├── check-conventions.sh # Mechanical project-rule checks
    ├── check-journal.sh     # Validates docs/journal entries
    ├── install-hooks.sh     # Point git at .githooks
    ├── smoke.sh             # Startup smoke test
    └── verify-release.sh    # Release metadata and tag consistency check
```

---

## Contributing

Perpend is a learning project and contributions are welcome. Start with
[`CONTRIBUTING.md`](CONTRIBUTING.md) for setup, the `dev` branch model, commit and verification
requirements, and the review workflow. Bug reports and feature requests use the GitHub issue
templates.

---

## Next Reads

Start with the [Handbook](docs/handbook/README.md) — it tells the full story.

| Chapter                                                       | What It Explains                                 |
| ------------------------------------------------------------- | ------------------------------------------------ |
| [Philosophy](docs/handbook/philosophy.md)                     | Why Perpend exists                               |
| [Vision](docs/handbook/vision.md)                             | Where the project is headed                      |
| [Principles](docs/handbook/principles.md)                     | The values that guide every decision             |
| [Architecture](docs/handbook/architecture.md)                 | How the project is organized                     |
| [Roadmap](docs/handbook/roadmap.md)                           | Current milestones and future direction          |
| [Style Guide](docs/handbook/style-guide.md)                   | Coding and writing conventions                   |
| [Folder Structure](docs/handbook/folder-structure.md)         | Repository layout and responsibilities           |
| [Plugin Guidelines](docs/handbook/plugin-guidelines.md)       | Standards for evaluating and integrating plugins |
| [Milestones](docs/handbook/milestones.md)                     | Lessons learned throughout the project           |
| [Release Process](docs/handbook/release-process.md)           | How versions are chosen, tagged, and verified    |
| [Architecture Decision Records](docs/adr/)                    | Significant engineering decisions                |
| [Research Notes](docs/handbook/research-notes.md)             | Investigations behind adopted technologies       |
| [Integration Patterns](docs/handbook/integration-patterns.md) | Guidance for optional workflow features          |
| [Agent Guide](docs/handbook/agent-guide.md)                   | How to work within the repository                |

---

## License

[MIT](LICENSE)
