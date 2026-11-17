# Proposal: Framework-aware Language Servers

## Why

Perpend currently enables four language servers: `lua_ls`, `vtsls`, `html`, and
`cssls`. TypeScript and plain HTML/CSS work, but the distribution cannot handle
single-file component frameworks. The Phase IV roadmap explicitly calls for
framework-aware language servers (Vue, Svelte, Astro, MDX) and a "missing
server" install hint so Perpend can handle any JavaScript framework.

There is also a silent failure mode: `vim.lsp.enable()` accepts a config whose
binary is absent, and the failure only appears as a generic spawn error when a
matching buffer opens. Users are not told what to install.

## What Changes

- Enable `vue_ls`, `svelte`, `astro`, and `mdx_analyzer` alongside the existing
  servers.
- Extend `vtsls` with the `vue` filetype and the `@vue/typescript-plugin` that
  `vue_ls` requires for TypeScript support.
- Detect `.mdx` as `markdown.mdx`, matching the conform formatter map, and let
  `mdx_analyzer` handle the filetype.
- Add a one-time, per-server install hint when a matching buffer opens and the
  server binary is neither on `$PATH` nor in the project's `node_modules/.bin`.

## Capabilities

### New Capabilities

- `framework-ls`: Vue, Svelte, Astro, and MDX language support.
- `lsp-install-hint`: Actionable notice naming the missing binary and install
  command.

### Modified Capabilities

- `typescript-ls`: `vtsls` now covers `vue` buffers and loads the Vue
  TypeScript plugin when it is available.

## Non-goals

- Adding Mason or any automatic server installer (ADR-004).
- Adding Treesitter parsers for Svelte, Astro, or MDX. Svelte and Astro parsers
  are marked unstable upstream, and nvim-treesitter has no MDX parser. The
  roadmap scopes language servers, not parsers.
- Adding Emmet, Tailwind, or other optional framework tooling.
- Bundling a TypeScript version or managing `typescript.tsdk` automatically.

## Impact

- **Dependencies**: none. The servers are external binaries on `$PATH`; missing
  ones only reduce capability.
- **Files**: `lua/config/lsp.lua`, `lua/config/autocmds.lua`.
- **Documentation**: README, `AGENTS.md`, folder structure, research note
  N-024, roadmap status, and this change set.

## Principles

- **Establish the reference**: the design follows the pinned nvim-lspconfig
  configs and Neovim's documented merge order.
- **Minimal change**: only the servers the roadmap names; no new plugins.
- **Documentation is part of the product**: caveats (TypeScript SDK for Astro,
  Vue plugin location) are recorded in N-024.

## Date

2026-11-17
