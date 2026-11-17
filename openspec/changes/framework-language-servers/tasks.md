# Tasks: Framework-aware Language Servers

## 1. Implementation

- [x] 1.1 Add `vue_ls`, `svelte`, `astro`, and `mdx_analyzer` to the server list
- [x] 1.2 Extend `vtsls` filetypes with `vue`
- [x] 1.3 Add `@vue/typescript-plugin` registration with workspace/global lookup
- [x] 1.4 Extend `mdx_analyzer` filetypes with `markdown.mdx`
- [x] 1.5 Detect `.mdx` as `markdown.mdx` in `config/autocmds.lua`
- [x] 1.6 Add the one-time missing-server install hint

## 2. Verification

- [x] 2.1 Run `bash scripts/smoke.sh`
- [x] 2.2 Resolve all eight LSP configs headlessly and check filetypes
- [x] 2.3 Verify `.mdx` filetype detection
- [x] 2.4 Verify one hint per server and no duplicates on a second buffer
- [x] 2.5 Verify `before_init` is safe when the Vue plugin is absent

## 3. Documentation

- [x] 3.1 Add research note N-024
- [x] 3.2 Update the README LSP requirements table and Phase IV status
- [x] 3.3 Update `AGENTS.md` server list and folder tree
- [x] 3.4 Update the folder structure LSP section
- [x] 3.5 Update the roadmap current status

## 4. Manual Checks

- [x] 4.1 Attach `vue_ls` + `vtsls` in a real Vue 3 project
- [x] 4.2 Attach `svelte` in a real Svelte project
- [x] 4.3 Attach `astro` in a real Astro project with TypeScript `<= 6.x`
- [x] 4.4 Attach `mdx_analyzer` in a real MDX project
