# Proposal: Community Onboarding

## Why

`v0.1.0` is public, but Perpend has no contributor entry point. The repository has no
`CONTRIBUTING.md`, no GitHub issue or pull request templates, and no Contributing section in the
README. The rules exist in `harness/process.md`, and CI now enforces them, but a new contributor has
to discover that by reading the whole tree. The roadmap (`docs/handbook/roadmap.md`) and the release
record (`openspec/changes/first-release-plan.md`) both name community onboarding as the remaining
Phase IV work.

## What Changes

- Add `CONTRIBUTING.md` covering setup, the `dev` branch model, commits, verification, hooks, and
  the review/journal workflow.
- Add a pull request template that targets `dev` and asks for the verification performed.
- Add bug-report and feature-request issue templates with a chooser configuration.
- Add a short Contributing section to `README.md`; update the roadmap status.
- Delete the merged remote branches `BashServer` and `feature/phase-iii-user-experience`.

## Non-goals

- Runtime behavior, plugins, the installer, or the release process.
- Making the reviewer or journal a required GitHub status check.
- Governance, maintainer roles, a CLA, or a support forum.
- A code of conduct. Perpend has no community to govern yet; revisit when there are regular
  contributors.
- Reproducing `harness/process.md`; the guide links to it.
- Cutting a release; onboarding precedes `0.2.0`.

## Impact

- Contributors get one starting point and the exact commands CI runs.
- Maintainers get pull requests that state the target branch and the verification performed.
- No runtime file changes; the diff is documentation and GitHub metadata.

## Principles

- Documentation is part of the product.
- Optimize for the next reader.
- Minimal change: link to the authoritative process instead of copying it.
