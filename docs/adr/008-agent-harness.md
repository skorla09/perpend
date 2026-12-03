# ADR-008: AGENT HARNESS LAYERING

## Status

Accepted

## Context

Perpend documents an engineering process across `AGENTS.md`, `docs/handbook/agent-guide.md`,
`docs/handbook/principles.md`, and `openspec/config.yaml`. The operational rules are duplicated and
drift; `AGENTS.md` alone is about 20 KB and is loaded on every session. The change-set workflow is a
folder convention with no validator, and documentation coupling is maintained by fix-up commits.

The project is also a testbed for a harness that should eventually run under other agent runtimes and
inside a product.

## Problem

How should the process be organized so that it is cheap to load, single-sourced, portable across
runtimes, and enforceable without turning judgment into a checklist?

## Decision

Separate the harness into three layers with one-directional dependencies.

- `harness/canon/` is runtime-agnostic: protocol, review rubric, and annotated exemplars. It changes
  when the engineering process changes, not when a runtime does.
- `harness/project.md` is Perpend-specific: plugins, LSP, keymaps, conventions, layout. It changes when
  Perpend changes.
- `harness/gates/` is executable: bash checks for branch, commit message, change-set structure, spec
  presence, docs coupling, formatting, and smoke. Adapters and CI invoke the same scripts.

`AGENTS.md` becomes a short spine: source-of-truth order, the protocol in one line per stage,
non-negotiables, and a path map. Depth loads on demand.

Process tiers S/M/L decide whether a change set is required. Gates enforce mechanics, never judgment.
Explicit opt-outs (`Docs: none — <reason>`) are required instead of silent passes.

## Rationale (Why)

A portable harness cannot live inside a runtime-specific prompt. Keeping canon free of Perpend and
runtime details is what lets the same files serve OpenCode, CI, and a product loop. Shell gates are the
lowest common denominator every runtime can execute, so enforcement does not depend on a plugin API.
The tiering and explicit opt-outs keep the rules from blocking legitimate small work, which is the
usual failure mode of process harnesses.

## Alternatives considered

1. **Keep everything in `AGENTS.md`.** Rejected — it grows with the project and the token cost is paid
   on every session; duplication with the Handbook already drifts.

2. **Install the OpenSpec CLI and rely on it.** Rejected for now — adds a Node dependency for four
   structural checks, and the existing change sets predate the tool.

3. **Advisory rules only.** Rejected — the drift-repair commits show that documentation alone does not
   hold.

4. **LLM-based review as a gate.** Rejected — non-deterministic and expensive before the mechanical
   checks exist.

## Consequences

### Benefits

- One canonical process, loaded in full only when needed.
- The same gates run locally, in CI, and under any agent runtime.
- Process violations surface at commit time instead of in later fix-up commits.

### Trade-off

- Two more top-level paths (`harness/`, `.githooks/`) to keep current.
- The docs-coupling gate needs an explicit opt-out for internal refactors, which is a small tax.
- The OpenSpec templates must stay structurally stable for the validator.

## Related Principles

- Documentation Is Part of the Product
- Every Component Has One Responsibility
- Minimal Change

## Review Notes

Revisit if the change-set format moves to a maintained CLI, or if a second runtime cannot run the gates
unchanged. Revisit the warn/block defaults after a month of use.
