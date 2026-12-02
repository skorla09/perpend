# ADR-006: SEMANTIC VERSIONING AND RELEASES

## Status

Accepted — branching model amended by [ADR-007](007-branching-model.md).

## Context

Perpend has no version number. `install.sh` and `update.sh` clone the `main` branch, and `lazy-lock.json` pins plugins but not the configuration itself. A user cannot state which Perpend they run, pin an installation to a known state, or tell whether an update changed behavior intentionally.

The project has entered Phase IV — Release & Distribution. The first public release needs an identity that users and maintainers can refer to.

## Problem

How should Perpend name, record, and distribute releases so that installations are reproducible and changes are communicated?

## Decision

Perpend follows Semantic Versioning 2.0.0.

- Versions use `MAJOR.MINOR.PATCH`.
- Git tags are annotated and prefixed with `v`: `v0.1.0`.
- `VERSION` at the repository root is the single source of truth. A release tag must match `v$(cat VERSION)`.
- Releases are tagged from `main`. Feature work happens on short-lived branches and merges into `main` before a release.
- Before `1.0.0`, `MINOR` releases may contain breaking changes. Breaking changes are called out in `CHANGELOG.md`, following SemVer's initial-development rule.
- `CHANGELOG.md` follows Keep a Changelog 1.1.0 and records notable user-facing changes.
- `install.sh` and `update.sh` accept `REPO_REF` so a user can install or update to a branch or tag. The default remains `main`.
- `:PerpendVersion` reports the installed version from `VERSION`.
- The release procedure is documented in `docs/handbook/release-process.md`.

## Rationale (Why)

A tag is the smallest artifact that gives a configuration an immutable identity. It uses tooling every contributor already has, adds no release service, and pairs naturally with the committed lockfile: the tag pins the configuration, the lockfile pins the plugins.

Semantic versioning communicates intent. It lets a user decide whether an update is routine or needs attention without reading every commit, and it gives issue reports a precise reference.

## Alternatives considered

1. Calendar versioning (`YYYY.MM`)
   Rejected — a date says when a release happened, not whether it is compatible. It gives users no signal for upgrade decisions.

2. No versions; track `main` only
   Rejected — installations cannot be pinned, a reported problem cannot be tied to a known state, and every update is implicitly a moving target.

3. A permanent `stable` branch in addition to `main`
   Rejected for now — it adds a second branch to keep in sync. Tags already mark stable commits, and `REPO_REF` can select one. Revisit if the project needs to support multiple release lines.

4. Automated release tooling (release-please, semantic-release)
   Rejected — the project is small enough that a documented manual checklist is clearer and has no dependency or token cost. Revisit when release volume justifies it.

## Consequences

### Benefits

- Every installation can be identified exactly.
- Users can pin, upgrade, and roll back by tag.
- Release notes have a stable home.
- The lockfile and the configuration version reinforce each other.

### Trade-off

- Maintainers must keep `VERSION`, the tag, and `CHANGELOG.md` in sync.
- The manual checklist can be skipped; the release process makes every step explicit and verifiable.
- Pre-1.0 releases do not promise backward compatibility, so users must read the changelog before a minor upgrade.

## Related Principles

- Reproducibility
- Explicitness
- Simplicity

## Review Notes

Revisit at `1.0.0`, when the public API — keymaps, configuration surface, and installer behavior — is stable enough to promise compatibility. Revisit the manual process if release frequency or contributor count makes automation worthwhile.
