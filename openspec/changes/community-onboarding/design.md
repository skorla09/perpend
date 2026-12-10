# Design: Community Onboarding

## Current State

- `README.md` explains install, update, versioning, the `dev` clone, and the symlinked maintainer
  setup. It has no Contributing section.
- `harness/process.md` owns the protocol, the review rubric, and the project facts.
- CI runs formatting, ShellCheck, conventions, the journal, the harness gates, smoke, and the
  installer round trip.
- `.github/` contains only the CI workflow and the toolchain action.
- Git history has no `CONTRIBUTING.md`, issue templates, pull request template, or code of conduct.

## Solution

### `CONTRIBUTING.md`

A root guide, because GitHub links it from the new-issue and new-pull-request screens. It covers:

1. What Perpend is and where the rules live (`AGENTS.md`, `harness/process.md`).
2. Setup: requirements, clone, `git switch dev`, the symlinked maintainer config, first launch.
3. The branch model: `main` is release-only; work starts on `dev` in a short-lived branch.
4. Hooks: `bash scripts/install-hooks.sh`.
5. Verification: the commands CI runs, grouped by scope.
6. Commits: conventional subject, body states the failure mode, change set for M/L, docs in the
   same commit.
7. Review: `/review-pr`, the read-only reviewer, and the journal.
8. Pull requests: target `dev`, use the template, keep one concern per PR.
9. Code of conduct and how to report a problem.

The guide links to the process document for depth; it does not duplicate the eight stages.

### Templates

- `.github/PULL_REQUEST_TEMPLATE.md`: summary, related issue or change set, change type, a
  verification checklist, a documentation checklist, and an explicit "targets `dev`" line.
- `.github/ISSUE_TEMPLATE/bug_report.yml`: description, reproduction, expected/actual, environment
  (Neovim, Perpend version, OS, install method), and relevant health output.
- `.github/ISSUE_TEMPLATE/feature_request.yml`: problem, proposal, alternatives, and a minimalism
  check against the roadmap.
- `.github/ISSUE_TEMPLATE/config.yml`: keep blank issues enabled so a report that fits neither form
  is not blocked.

### Code of conduct

Deferred. Perpend has no community to govern yet, and a code without an active reporting process is
a promise the project cannot keep. The deferral and the condition to revisit are recorded here; the
guide does not link a code of conduct.

### README and roadmap

Add a short Contributing section that points at the guide and the templates. Update the Phase IV
status in `README.md` and `docs/handbook/roadmap.md` so neither says onboarding is still missing.
Do not declare Phase IV complete; that is a separate sign-off.

### Branch cleanup

`BashServer` and `feature/phase-iii-user-experience` are ancestors of `origin/dev`. The release
record already calls for deleting them.

## Alternatives Considered

- **Put the guide in `docs/handbook/`.** Rejected: GitHub surfaces a root `CONTRIBUTING.md` on the
  contribution screens; a handbook chapter would be one click farther and less discoverable.
- **Copy the eight stages and the review rubric into the guide.** Rejected: two sources drift. The
  guide summarizes and links to `harness/process.md`.
- **Use one issue template for everything.** Rejected: bug reports need environment and reproduction
  fields; feature requests need a problem statement and a minimalism check. The forms differ.
- **Adopt Contributor Covenant 2.1 now.** Deferred: there is no community to govern yet, and an
  enforcement contact adds a commitment before there is a need. Revisit when the project has regular
  contributors.
- **Add a CLA or governance document.** Rejected: premature for a single-maintainer project in
  initial development; it adds friction without a decision it protects.

## Risks

- **The guide drifts from CI.** Mitigation: the verification section lists the commands the gates
  already run, and the reviewer checks documentation against behavior. A future gate could compare
  the commands, but that is not worth building now.
- **The templates over-specify.** Mitigation: keep the fields short and allow free-form issues.
- **Onboarding looks incomplete without a code of conduct.** Mitigation: the change set records the
  deferral and the condition to revisit, so the absence is a decision rather than an oversight.
- **Onboarding is mistaken for phase completion.** Mitigation: the roadmap notes that phase closure is
  a separate sign-off.

## Testing Strategy

- Run `bash scripts/check-journal.sh`, `bash scripts/check-conventions.sh`, and the harness gates;
  the change set must pass `change-lint.sh` strictly.
- Validate the workflow with `actionlint` and parse each issue form as YAML.
- Check that the README and guide links resolve to tracked files.
- Check each issue form against GitHub's schema: `name`, `description`, and a `body` with valid
  `type` values.
- The change is documentation only, so the smoke and installer checks are not strictly required;
  run the standard gates before the commit anyway.
