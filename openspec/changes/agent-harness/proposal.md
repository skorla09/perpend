# Proposal: Agent Harness

## Why

Perpend's engineering process is documented but not enforced. `AGENTS.md` is a 20 KB prompt that
restates `docs/handbook/agent-guide.md`; both drift. The change-set workflow exists under `openspec/`
but nothing requires it, and documentation coupling is maintained by fix-up commits. An agent can
edit behavior, skip the change set, and leave the docs describing the old state without any signal.

## What Changes

- Consolidate the process into `harness/process.md`: protocol, review rubric, Perpend facts, and a
  separate `harness/exemplars/` directory.
- Reduce `AGENTS.md` to a spine that points at the process and exemplars.
- Add shell gates under `harness/gates/` for branch, commit message, change-set structure, spec
  presence, docs coupling, formatting, and smoke.
- Add a structural validator for `openspec/changes/` (the OpenSpec CLI is not installed).
- Wire the gates into git hooks and CI.

## Capabilities

### New Capabilities

- `harness-process`: Perpend's process definition and project facts.
- `harness-gates`: enforceable checks for the documented workflow.

### Modified Capabilities

- `agent-instructions`: `AGENTS.md` becomes a spine; depth moves to `harness/process.md`.

## Non-goals

- Making the harness portable to other projects or agent runtimes. The harness is Perpend-specific;
  a second consumer can copy what applies.
- Installing or depending on the OpenSpec CLI.
- Gating judgment (which ADR applies, whether scope is right). Gates check mechanics only.
- Changing Neovim behavior. This change does not touch runtime code.

## Impact

- **Dependencies**: none. Bash, git, nvim, and stylua are already required.
- **Files**: `AGENTS.md`, `harness/`, `.githooks/`, `scripts/install-hooks.sh`, CI workflow.
- **Documentation**: this change set; `AGENTS.md` shrinks; `harness/process.md` inherits the facts;
  the folder-structure chapter and README tree gain the new paths.

## Principles

- **Documentation is part of the product**: the process becomes executable, not just described.
- **Every component has one responsibility**: the process document defines, exemplars illustrate,
  gates enforce.
- **Minimal change**: M0/M1 touch no runtime behavior.

## Date

2026-12-03
