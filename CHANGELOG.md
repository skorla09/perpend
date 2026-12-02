# Changelog

All notable changes to Perpend are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and Perpend follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- `main` is now release-only and development happens on `dev`; `install.sh` and `update.sh` still follow `main`, so the default install and update path always resolves to the latest release (ADR-007).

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
