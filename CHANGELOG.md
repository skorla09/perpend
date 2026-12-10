# Changelog

All notable changes to Perpend are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and Perpend follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.1] - 2026-12-10

### Fixed

- CI validates the commit range from the commit that introduced the harness gates, so promoting `dev` to `main` no longer fails on commits that predate them.

## [0.2.0] - 2026-12-10

### Added

- Markdown language server (`marksman`) for `markdown` buffers; `.mdx` stays with `mdx_analyzer`.
- JSON and JSONC language server (`vscode-json-language-server`).
- Agent harness: a Perpend process document in `harness/process.md`, annotated exemplars in `harness/exemplars/`, and commit gates for branch, change-set structure, spec presence, docs coupling, commit format, formatting, and smoke (ADR-008).
- `scripts/install-hooks.sh` wires the gates into `.githooks/`.
- CI (`.github/workflows/ci.yml`) runs formatting, ShellCheck, convention checks, the journal check, the harness gates and commit-range check, the smoke test, and an installer round trip on every push to `dev`/`main` and every pull request; it restores the pinned plugins before the smoke gate.
- `scripts/verify-release.sh` checks that `VERSION`, `CHANGELOG.md`, `lazy-lock.json`, and the release tag agree.
- `scripts/verify-release.sh --consistency` checks the invariants that hold on every commit, so CI can run it without requiring a release version.
- `scripts/check-conventions.sh` enforces the mechanical rules from `AGENTS.md` and the ADRs: no Mason, the native LSP API, `vim.keymap.set`, no hardcoded shell path, and a committed lockfile.
- `.opencode/agents/reviewer.md` and `/review-pr` provide a read-only reviewer that checks a change against the project rules and reports findings with a fix and a verification command.
- `docs/journal/` records review findings and how they were resolved, one file per pull request; `scripts/check-journal.sh` validates entry shape in CI.
- `CONTRIBUTING.md` explains setup, the `dev` branch model, commit format, verification, and review for new contributors.
- GitHub issue templates (bug report, feature request) and a pull request template that targets `dev` set expectations before a change is opened.
- `install.sh` accepts `--source DIR` to install from a local checkout and `--dry-run` to preview an install without changing the install directory.

### Changed

- `main` is now release-only and development happens on `dev`; `install.sh` and `update.sh` still follow `main`, so the default install and update path always resolves to the latest release (ADR-007).
- The smear cursor no longer draws particles. The particle configuration and the overrides that match the plugin defaults stay commented for future use; the trail keeps `damping` 0.65.
- `AGENTS.md` is now a short spine that points at `harness/process.md` instead of duplicating the operational doctrine.
- The release checklist verifies the finalized `dev` state, fast-forwards `main`, and pushes the branch and tag atomically.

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
