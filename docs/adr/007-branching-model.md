# ADR-007: BRANCHING MODEL

## Status

Accepted

## Context

Perpend completed its first release (`v0.1.0`) using a single long-lived branch. Feature work happened on short-lived branches, but they merged into `main`, and `main` was also the branch tagged for releases (ADR-006).

That arrangement was acceptable while the project had no released installations. It does not survive public adoption. `install.sh` and `update.sh` default to `main`, so every commit pushed to `main` — released or not — became the default installation state for users. A half-finished feature merged to `main` could reach a user who ran `update.sh` between releases, and a user reporting a problem had no way to know whether they ran a released state.

The repository also carried an `origin/dev` branch with no documented purpose, and the first release handoff (`openspec/changes/first-release-plan.md`) recorded that ambiguity as an open question.

## Problem

How should branches be organized so that the default installation path only ever resolves to a released state, while development can continue integrating work without exposing it to users?

## Decision

Perpend separates integration from release.

- `main` is release-only. It carries no direct commits and is branch-protected. It advances only by fast-forwarding to a `dev` state that has been finalized and verified, so every commit on `main` belongs to a release.
- `dev` is the integration branch. It holds the newest development state and is the default base and merge target for contributions.
- Feature work happens on short-lived `feature/`, `fix/`, and `docs/` branches created from `dev` and merged back into `dev`. These branches are never merged into `main` directly.
- `hotfix/` branches start from `main`, because `dev` may contain unreleased work (see `docs/handbook/release-process.md`).
- Tags remain the releases. There are no permanent release branches; ADR-006 is unchanged on versioning.
- `VERSION` carries the development version with a `-dev` suffix on `dev` (`0.2.0-dev`) and only released versions on `main`.
- `install.sh` and `update.sh` continue to default to `main`. That default now means "latest release" by design, not incidentally. `REPO_REF=dev` selects the unreleased state.
- Releases are published manually from the GitHub UI using the changelog entry as the notes.
- The repository's default branch stays `main`, because the `raw.githubusercontent.com/.../main/install.sh` install path and GitHub Releases depend on it.

## Rationale (Why)

The default installation path is a promise. A user who runs the documented install command should receive a state the project has named and verified, and the lowest-cost way to guarantee that is to make the released state the only thing that branch contains.

`dev` also gives contributors a stable target. Feature branches churn and stale; a single integration branch keeps multi-commit work coordinated before promotion, and keeps release mechanics out of everyday development.

Separating the two roles costs one branch and one promotion step. Merging features directly into `main` costs the guarantee that `main` is a released state, which is the guarantee the release process exists to provide.

## Alternatives considered

1. Keep merging feature branches into `main`
   Rejected — it makes `main` simultaneously the integration and release branch. Any push to `main` becomes the default installation, which is exactly the exposure this decision removes.

2. Git-flow with permanent `release/*` branches and `develop`
   Rejected — Perpend supports one release line at a time. Permanent release branches add synchronization work with no corresponding benefit; a fast-forward promotion preserves a linear release history.

3. Trunk-based development with releases marked only by tags
   Rejected — tags alone do not stop unreleased commits from reaching `main`. Trunk-based works when `main` is always releasable; Perpend's integration work is not continuous enough to promise that.

4. Rename the default branch to `dev` and release from tags only
   Rejected — installers, raw install URLs, and GitHub Releases all assume `main`. Renaming would break the documented entry points without adding a guarantee that the promotion rule does not already provide.

## Consequences

### Benefits

- The default install and update path only resolves to a released state.
- Every commit on `main` is attributable to a release.
- Contributors have one obvious base branch.
- The release checklist has a single promotion step, which is easy to verify.

### Trade-off

- Contributors must target `dev`; a pull request opened against `main` is a mistake to correct, not a merge candidate.
- Hotfixes require a back-merge from `main` into `dev`, including a `CHANGELOG.md` reconciliation.
- A user who installed `REPO_REF=dev` and then runs the default `update.sh` is moved back to the latest release. This must be stated wherever `REPO_REF` is documented.
- One more branch to keep current: `dev` must be re-bumped to a `-dev` version after each release.

## Related Principles

- Reproducibility
- Explicitness
- Documentation Is Part of the Product

## Review Notes

Revisit if Perpend needs to support more than one release line at a time (for example, maintaining `0.x` and `1.x` in parallel), which would justify permanent release branches. Revisit the manual release workflow if release frequency or contributor count makes automation worthwhile (ADR-006).

Two promotion variants were weighed and deliberately not adopted at this scale:

- **Merge commits on promotion** (`git merge --no-ff dev` into `main`) would make each release visible in `main`'s first-parent history, but `main` and `dev` would diverge permanently: `dev` would no longer contain the tagged commit, and every later promotion would be a real merge with conflict potential. Revisit if promotion acquires a review gate that makes the merge commit itself worth recording.
- **A short-lived `release/x.y.z` branch** would isolate finalization while `dev` keeps accepting merges, but it adds steps to every release whether or not that isolation is used, and once deleted it leaves no history beyond the tag. Adopt it if a release must be interrupted or held while `dev` moves, or if more than one person can merge into `dev`.

Neither variant changes the durable release record: the annotated tag, the GitHub release, and `CHANGELOG.md` carry it in all three flows.
