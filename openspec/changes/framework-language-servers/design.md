# Design: Framework-aware Language Servers

## Current State

`lua/config/lsp.lua` enables `lua_ls`, `vtsls`, `html`, and `cssls`. The server
configs come from the pinned `nvim-lspconfig` (ADR-004). A missing binary is
accepted by `vim.lsp.enable()`; when a matching buffer opens, Neovim emits a
generic spawn error but does not say which package to install.

Three framework details drive the design:

1. `vue_ls` only handles the HTML/CSS sections of a Vue SFC. TypeScript support
   requires a second client (`vtsls`) with `@vue/typescript-plugin` registered.
2. nvim-lspconfig's `vtsls` filetypes do not include `vue`, and its
   `mdx_analyzer` filetypes do not include `markdown.mdx`.
3. Neovim 0.12 does not detect `.mdx` at all.

## Solution Components

### 1. Server list

`lua/config/lsp.lua` keeps one table with each server's name, expected binary,
and install command. The same table drives enabling and the install hint, so
the two cannot drift.

| Server | Binary | Package |
| ------ | ------ | ------- |
| `vue_ls` | `vue-language-server` | `@vue/language-server` |
| `svelte` | `svelteserver` | `svelte-language-server` |
| `astro` | `astro-ls` | `@astrojs/language-server` |
| `mdx_analyzer` | `mdx-language-server` | `@mdx-js/language-server` |

### 2. Configuration precedence

Neovim resolves `vim.lsp.Config` by merging every `lsp/<name>.lua` found on
`runtimepath`, with later entries overriding earlier ones. The user config
directory is earlier than plugin directories, so a project file such as
`lsp/vtsls.lua` loses overlapping keys to nvim-lspconfig's copy.

Perpend therefore overrides framework keys with `vim.lsp.config()`, which has
higher precedence than any `lsp/*.lua` file. `lsp/lua_ls.lua` stays as-is
because it only adds keys that nvim-lspconfig does not define.

### 3. Vue TypeScript plugin

`vtsls` gets `vue` in its filetypes and a `before_init` hook that locates
`@vue/language-server`:

1. `<root>/node_modules/@vue/language-server` (workspace install),
2. `$(npm root -g)/@vue/language-server` when `vue-language-server` is on
   `$PATH` (global install).

The lookup is lazy and the global result is cached. If neither path exists, the
plugin is not registered, so plain TypeScript projects are unaffected. No
`npm` process runs unless the Vue server is installed.

The config declares `settings = {}` even when the plugin is absent.
`Client.create()` binds `client.settings` to that table before `before_init`
runs, so `before_init` mutates it in place; replacing `config.settings` would
leave `client.settings` stale and `workspace/configuration` would return the
old value.

### 4. MDX filetype

`lua/config/autocmds.lua` registers `vim.filetype.add({ extension = { mdx =
"markdown.mdx" } })`, the same filetype used by the conform formatter map.
`mdx_analyzer` is extended to accept both `mdx` and `markdown.mdx` so buffers
created before the rule, or with `:set ft=mdx`, still attach.

### 5. Missing-server hint

A `FileType` autocmd checks each configured server whose `filetypes` contains
the buffer filetype. If the binary is not on `$PATH` — or, when the config uses
a function `cmd`, not in `<project>/node_modules/.bin` — Perpend sends one
`vim.notify` for that server with the install command. State is kept in memory,
so each server warns at most once per session.

The project-local check matters because nvim-lspconfig's `html`, `cssls`,
`svelte`, and `astro` configs resolve `node_modules/.bin` before falling back
to `$PATH`. `vue_ls` and `mdx_analyzer` use table commands, so a project-local
copy does not help there and must not suppress the hint.

## Alternatives Considered

- **Mason or another installer.** Rejected: violates ADR-004 and adds a
  dependency plus a runtime install step.
- **Per-server files for vtsls and mdx_analyzer.** Rejected: the merge order
  makes them silently ineffective for keys nvim-lspconfig already defines.
- **Startup scan for every binary.** Rejected: warns about unused framework
  servers on every launch.
- **Installing Treesitter parsers.** Rejected: Svelte and Astro parsers are
  unstable, and there is no MDX parser in nvim-treesitter. Highlighting falls
  back to Neovim's defaults.
- **Bundling TypeScript.** Rejected: the Astro server expects the workspace's
  TypeScript. Users must pin TS `<= 6.x` or install it in the workspace until
  the server supports TypeScript 7.

## Risks

- **Astro with TypeScript 7.** `typescript.tsdk` cannot resolve because TS 7
  dropped `tsserverlibrary.js`. Documented as a caveat; no workaround is
  imposed on users.
- **Vue version support.** `vue_ls` supports Vue 3 by default; Vue 2 needs
  additional upstream configuration.
- **Double notice.** Neovim still emits its generic spawn error next to the
  actionable hint. Suppressing it would require disabling the server at
  runtime, which is more invasive than the benefit.

## Testing Strategy

1. `bash scripts/smoke.sh` passes.
2. Headless resolution shows all eight configs with the intended filetypes.
3. `.mdx` resolves to `markdown.mdx`.
4. Opening a `.svelte` file produces exactly one hint per server, with no
   duplicate on a second buffer.
5. `before_init` does nothing when the Vue plugin is absent.
