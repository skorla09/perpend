# Proposal: Agent Harness

## Why

Perpend's engineering process is documented but not enforced. `AGENTS.md` is a 20 KB prompt that
restates `docs/handbook/agent-guide.md`; both drift. The change-set workflow exists under `openspec/`
but nothing requires it, and documentation coupling is maintained by fix-up commits. An agent can
edit behavior, skip the change set, and leave the docs describing the old state without any signal.

## What Changes

- Extract the runtime-agnostic process into `harness/canon/`: protocol, review rubric, and annotated
  exemplars.
- Move Perpend-specific facts into `harness/project.md`.
- Reduce `AGENTS.md` to a spine that points at canon and project facts.
- Add shell gates under `harness/gates/` for branch, commit message, change-set structure, spec
  presence, docs coupling, formatting, and smoke.
- Add a structural validator for `openspec/changes/` (the OpenSpec CLI is not installed).
- Wire the gates into git hooks and CI.

## Capabilities

### New Capabilities

- `harness-canon`: portable process definition.
- `harness-gates`: enforceable checks for the documented workflow.

### Modified Capabilities

- `agent-instructions`: `AGENTS.md` becomes a spine; depth moves to canon and project files.

## Non-goals

- Shipping the harness inside a product. The process layer comes first; the product adapter is a
  later change.
- Installing or depending on the OpenSpec CLI.
- Gating judgment (which ADR applies, whether scope is right). Gates check mechanics only.
- Changing Neovim behavior. This change does not touch runtime code.

## Impact

- **Dependencies**: none. Bash, git, nvim, and stylua are already required.
- **Files**: `AGENTS.md`, `harness/`, `.githooks/`, `scripts/install-hooks.sh`, CI workflow.
- **Documentation**: this change set; `AGENTS.md` shrinks; `harness/project.md` inherits the facts;
  the folder-structure chapter and README tree gain the new paths.

## Principles

- **Documentation is part of the product**: the process becomes executable, not just described.
- **Every component has one responsibility**: canon judges, project describes, gates enforce.
- **Minimal change**: M0/M1 touch no runtime behavior.

## Date

2026-12-03
