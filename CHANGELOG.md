# Changelog

All notable changes to Perpend are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and Perpend follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Markdown language server (`marksman`) for `markdown` buffers; `.mdx` stays with `mdx_analyzer`.
- JSON and JSONC language server (`vscode-json-language-server`).
- Agent harness: a Perpend process document in `harness/process.md`, annotated exemplars in `harness/exemplars/`, and commit gates for branch, change-set structure, spec presence, docs coupling, commit format, formatting, and smoke (ADR-008).
- `scripts/install-hooks.sh` wires the gates into `.githooks/`; the `gates` CI workflow runs the same checks and the gate self-test, restores pinned plugins before the smoke gate, and `ci.sh` re-checks each commit in the range for message, spec, and docs coupling.

### Changed

- `main` is now release-only and development happens on `dev`; `install.sh` and `update.sh` still follow `main`, so the default install and update path always resolves to the latest release (ADR-007).
- `AGENTS.md` is now a short spine that points at `harness/process.md` instead of duplicating the operational doctrine.

### Fixed

- HTML and CSS servers now attach to `.xhtml` and `.sass` buffers, so the missing-server hint also fires for those filetypes.
- `install.sh` refuses to run when the config directory is a symlink instead of silently replacing it with a standalone copy.
- `mdx_analyzer` no longer declares the nonexistent `mdx` filetype, which produced an `Unknown filetype` warning in `:checkhealth vim.lsp`.

## [0.1.0] - 2026-12-01

### Added

- Layered configuration with native LSP, Treesitter, formatting, linting, diagnostics, Telescope, Git integration, and the Phase III interface.
- Framework-aware language servers for Vue, Svelte, Astro, and MDX, plus Bash, with a one-time missing-server install hint.
- `install.sh` and `update.sh`, including `REPO_REF` support for installing or updating a specific branch or tag.
- `:PerpendVersion` and a `VERSION` file that identify the installed configuration.
- Two-space Lua indentation enforced by `stylua.toml`.

### Changed

- The configured shell is respected; a fallback applies only when it is not executable.

### Fixed

- The installer checks for WSL clipboard tools instead of X11 tools on WSL.
