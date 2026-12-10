# Tasks: Agent Harness

## 1. Implementation

- [x] 1.1 Consolidate the protocol, review rubric, and Perpend inventory into `harness/process.md`;
      move the three annotated exemplars to `harness/exemplars/`.
- [x] 1.2 Reduce `AGENTS.md` to a spine.
- [x] 1.3 Add the structural change-set validator in bash (`core/change-lint.sh`); audit mode
      reports legacy gaps without blocking.
- [x] 1.4 Add the gates: `branch`, `stylua`, `smoke`, `change-lint`, `spec-present`,
      `docs-coupled`, `commit-msg`, `keymap-desc`.
- [x] 1.5 Wire the gates into `.githooks/` and add `scripts/install-hooks.sh`.
- [x] 1.6 Add the CI workflow that runs `pre-commit.sh --all` and the gate self-test.
- [x] 1.7 Add `ci.sh` so CI checks every commit in the range for message format, spec presence,
      and docs coupling; the staged gates alone cannot see a checkout.
- [x] 1.8 Point CI at the checkout and restore pinned plugins before the smoke gate; cache plugins
      and parsers by lockfile so the clean runner matches an installed configuration.

## 2. Verification

- [x] 2.1 `bash harness/gates/selftest.sh` blocks every rule it is meant to block and passes a
      clean change.
- [x] 2.2 `bash harness/gates/pre-commit.sh --all` exits 0 on `dev`; the audit prints warnings
      for change sets written before this harness.
- [x] 2.3 `bash scripts/smoke.sh` passes untouched.
- [x] 2.4 Manual: install the hooks (`scripts/install-hooks.sh`) and confirm a bad commit message is
      rejected in a real worktree.
- [x] 2.5 The self-test also covers `ci.sh`: a clean commit range passes and a commit without a
      body, docs, or change set blocks.
- [ ] 2.6 Manual: open a pull request and confirm the CI job runs the same gates.

## 3. Documentation

- [x] 3.1 Add the change set (`proposal.md`, `design.md`, `tasks.md`) and ADR-008.
- [x] 3.2 Update the README and folder-structure chapter with `harness/` and `.githooks/`.
- [x] 3.3 Add an Unreleased entry to `CHANGELOG.md`.
- [x] 3.4 Mark `docs/handbook/agent-guide.md` as superseded by `harness/process.md`, with a pointer
      and a note that the process document wins. Full removal is deferred until no reference depends
      on it.

## 4. Follow-up

- [ ] 4.1 After one week, promote `spec-present`, `docs-coupled`, and the reference check to
      block.
- [ ] 4.2 Backfill the legacy change sets reported by `change-lint.sh --all`.
