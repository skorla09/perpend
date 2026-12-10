# Design: Agent Harness

## Current State

The process is spread across `AGENTS.md`, `docs/handbook/agent-guide.md`, `principles.md`, and
`openspec/config.yaml`. `AGENTS.md` duplicates the operational rules and is loaded every session.
`openspec/changes/` is a folder convention; the CLI is not installed, so nothing validates it.
`scripts/smoke.sh` is the only executable check. Documentation coupling is upheld by hand and by
fix-up commits.

## Solution Components

### 1. Two parts

- **Process** (`harness/process.md` + `harness/exemplars/`): protocol, review rubric, Perpend facts,
  and annotated examples. It changes when Perpend's process or facts change.
- **Gates** (`harness/gates/`): shell scripts. The only part a hook or CI must invoke.

The process is Perpend-specific. A hook, CI, or agent runtime is correct when it runs the same gates
against the same process.

### 2. Tiering

S/M/L classify the change before work. Tier determines whether a change set is required; it never
lowers the verification bar for behavior changes.

### 3. Gates

`pre-commit.sh --staged` runs branch, stylua, smoke, and change-lint. `commit-msg.sh` runs
subject/body/refs, spec-present, and docs-coupled, because it has both the message and the index.
CI has no index, so `ci.sh <base-ref>` walks every commit in the range and runs the same
`commit-msg.sh` against that commit's message and changed paths. Each gate has
`MODE=warn|block` for a one-line ratchet.

### 4. Explicit opt-outs

`Docs: none — <reason>`, `Change: none — <reason>`, `ADR: none — <reason>`.
Silence is not a pass. This keeps internal refactors possible without weakening the rule.

### 5. Validator

Bash, no dependency. Checks required headings and section presence, not prose quality. Root-level
`openspec/changes/*.md` files are not change directories and are skipped.

## Alternatives Considered

- **Keep everything in AGENTS.md.** Rejected: it grows with the project and is paid on every session.
- **Install the OpenSpec CLI.** Rejected for now: adds a Node dependency for four structural checks.
- **Advise, don't gate.** Rejected: the drift-repair commits show advice is not enough.
- **LLM-based review as a gate.** Rejected: non-deterministic and expensive before the mechanical gates
  exist.

## Risks

- **False positives** block legitimate work. Mitigation: warn-mode ratchet and explicit opt-outs.
- **Two sources of truth** reappear if `harness/process.md` is not updated. Mitigation: the docs gate
  covers behavior changes, and `AGENTS.md` points to one location.
- **Gate bypass** (hooks are local). Mitigation: CI runs `--all`; the reviewer agent runs the same
  invocation before it reports.

## Testing Strategy

1. `harness/gates/selftest.sh` fails each gate deliberately, then passes a clean case.
2. `pre-commit.sh --all` passes on `dev`.
3. `bash scripts/smoke.sh` passes untouched.
4. The validator runs against every existing change set and reports only genuine gaps.
5. CI points Neovim at the checkout, restores pinned plugins from `lazy-lock.json`, then runs the
   gates. The plugin and parser cache is keyed by the lockfile and the treesitter list, so the smoke
   gate runs against the same configuration a user installs.
