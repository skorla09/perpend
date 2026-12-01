# Proposal: Release Process and Versioning

## Why

Perpend has no version number. `install.sh` and `update.sh` follow `main`, so a user cannot pin an installation, identify the configuration in a bug report, or tell whether an update changed behavior intentionally. The Phase IV roadmap calls for a release process and versioning before the first public release.

## What Changes

- Add `VERSION` as the single source of truth and adopt Semantic Versioning 2.0.0.
- Tag releases from `main` with annotated `vMAJOR.MINOR.PATCH` tags.
- Document the versioning policy and release checklist in `docs/handbook/release-process.md`, with the decision recorded in ADR-006.
- Add `CHANGELOG.md` in Keep a Changelog 1.1.0 form.
- Let `install.sh` accept `REPO_REF`, matching the existing `update.sh` support, so either script can install or update a branch or tag.
- Add `:PerpendVersion` through `lua/config/version.lua` and assert it in the startup smoke test.
- Copy `VERSION` during install and update, and report the version in both scripts.

## Capabilities

### New Capabilities

- `versioning`: A recorded version, matching release tags, and a changelog.
- `release-process`: A repeatable, verifiable procedure for cutting and publishing a release.
- `version-command`: `:PerpendVersion` reports the installed configuration version.

### Modified Capabilities

- `installation`: `install.sh` can install a tag or branch through `REPO_REF`.
- `updates`: `update.sh` copies and reports `VERSION`.

## Non-goals

- Creating the first release tag in this change. The process is prepared; the release is cut when the maintainer approves the version and tree state.
- Automated release tooling (release-please, semantic-release) or CI workflows.
- A permanent `stable` branch.
- Community onboarding documents.

## Impact

- **Dependencies**: none.
- **Files**: `VERSION`, `CHANGELOG.md`, `install.sh`, `update.sh`, `scripts/smoke.sh`, `lua/config/lazy.lua`, `lua/config/version.lua`.
- **Documentation**: ADR-006, the Release Process chapter, research note N-027, README, `AGENTS.md`, folder structure, roadmap, and the Handbook reading order.

## Principles

- **Reproducibility**: a tag pins the configuration; `lazy-lock.json` pins the plugins.
- **Minimal change**: Git tags and a text file, with no release service or new runtime dependency.
- **Documentation is part of the product**: the versioning rule and the release checklist are written down and verifiable.

## Date

2026-11-30
