# Design: Release Process and Versioning

## Current State

`install.sh` and `update.sh` resolve `main` by default. `update.sh` already accepts `REPO_REF`, but `install.sh` does not. No file records the configuration version, and no tags exist. `lazy-lock.json` pins plugins, so an unversioned configuration is the only missing half of a reproducible install.

## Solution Components

### 1. Version source and tags

`VERSION` holds a Semantic Versioning string. During development it may carry a `-dev` suffix (`0.1.0-dev`); a release removes the suffix.

Releases are annotated Git tags with a `v` prefix, created from `main`:

```bash
git tag -a "v$(cat VERSION)" -m "Perpend $(cat VERSION)"
```

The tag must match `VERSION`. Perpend stays in the `0.y.z` initial-development range until the public configuration surface is stable enough for `1.0.0` (ADR-006).

### 2. Installer and updater refs

`install.sh` gains `REPO_REF`, defaulting to `main`, and clones with `--branch "$REPO_REF"`. `update.sh` already resolves `REPO_REF`. Both accept tags, so a user can hold a known state:

```bash
REPO_REF=v0.1.0 bash install.sh
REPO_REF=v0.1.0 bash update.sh
```

Both scripts copy `VERSION` into the configuration directory and print the installed version.

### 3. Version command

`lua/config/version.lua` reads `VERSION` through `vim.api.nvim_get_runtime_file("VERSION", false)`, so it works for an installed configuration and for a runtime-path checkout. It returns `"unknown"` when the file is absent and registers:

```
:PerpendVersion
```

The module is required from `lua/config/lazy.lua`, which already loads the other global configuration modules.

### 4. Changelog

`CHANGELOG.md` follows Keep a Changelog 1.1.0. It keeps `## [Unreleased]` at the top; a release moves those entries under a dated version heading and leaves the section empty for the next release.

The changelog describes user-facing changes, not commit history.

### 5. Release checklist

`docs/handbook/release-process.md` defines the order:

1. prepare `main`,
2. run the smoke test and `stylua --check`,
3. update `VERSION` and `CHANGELOG.md`,
4. commit, tag, and push,
5. publish a GitHub release from the tag,
6. install the tag into a temporary directory and verify `:PerpendVersion` and the updater dry run,
7. return `VERSION` to the next development version.

### 6. Verification

`scripts/smoke.sh` asserts that `VERSION` parses as a semantic version and that `:PerpendVersion` exists. The release checklist verifies the published tag by installing it.

## Alternatives

ADR-006 records the alternatives: calendar versioning, no versions, a permanent `stable` branch, and automated release tooling.

## Testing

- `bash scripts/smoke.sh`
- `stylua --check .`
- `bash -n install.sh update.sh`
- Install a local checkout into a temporary `NVIM_DIR` and run `:PerpendVersion`.
- Run `update.sh --source . --dry-run` against the same directory.
