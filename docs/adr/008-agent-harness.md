# ADR-008: AGENT HARNESS

## Status

Accepted

## Context

Perpend documents an engineering process across `AGENTS.md`, `docs/handbook/agent-guide.md`,
`docs/handbook/principles.md`, and `openspec/config.yaml`. The operational rules are duplicated and
drift; `AGENTS.md` alone is about 20 KB and is loaded on every session. The change-set workflow is a
folder convention with no validator, and documentation coupling is maintained by fix-up commits.

The harness was first sketched as a portable canon that could serve other projects and runtimes. On
review, every "portable" layer already depended on Perpend's branch model, OpenSpec change sets, ADR
and research-note references, and Neovim-specific gates. The abstraction bought no portability and
cost a layer to maintain.

## Problem

How should the process be organized so that it is cheap to load, single-sourced, and enforceable
without turning judgment into a checklist — within Perpend?

## Decision

Keep two layers, both Perpend-specific, plus a short entry point.

- `harness/process.md` is the operating process: the protocol, the review rubric, and the project
  facts (plugins, LSP, keymaps, conventions, layout). It changes when Perpend's process or facts
  change.
- `harness/gates/` is executable: bash checks for branch, commit message, change-set structure, spec
  presence, docs coupling, formatting, and smoke. Hooks and CI invoke the same scripts.
- `harness/exemplars/` holds annotated examples of the standard.

`AGENTS.md` is a short spine: read order, the protocol in one line per stage, non-negotiables, and a
path map. Depth loads on demand.

Process tiers S/M/L decide whether a change set is required. Gates enforce mechanics, never judgment.
Explicit opt-outs (`Docs: none — <reason>`) are required instead of silent passes.

## Rationale (Why)

The value is enforcement and a smaller always-loaded prompt, not reuse. Shell gates give deterministic
checks that do not depend on a runtime's plugin API. Keeping the process in one Perpend-specific
document removes the question of which layer a rule belongs to and eliminates a portability seam that
was never exercised.

If a second project needs the harness, copying a clean Perpend-specific implementation and deleting
what does not apply is cheaper than maintaining a configuration layer before a second consumer exists.

The tiering and explicit opt-outs keep the rules from blocking legitimate small work, which is the
usual failure mode of process harnesses.

## Alternatives considered

1. **Keep everything in `AGENTS.md`.** Rejected — it grows with the project and the token cost is paid
   on every session; duplication with the Handbook already drifts.

2. **A runtime-agnostic canon split from a project overlay.** Rejected — the canon already depended on
   Perpend's branch model, change-set format, and ADR references, so the split did not make it
   portable. Revisit only when a second consumer wants to run the gates unchanged.

3. **Install the OpenSpec CLI and rely on it.** Rejected for now — adds a Node dependency for four
   structural checks, and the existing change sets predate the tool.

4. **Advisory rules only.** Rejected — the drift-repair commits show that documentation alone does not
   hold.

5. **LLM-based review as a gate.** Rejected — non-deterministic and expensive before the mechanical
   checks exist.

## Consequences

### Benefits

- One Perpend-specific process document, loaded in full only when needed.
- The same gates run locally and in CI.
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

Revisit if the change-set format moves to a maintained CLI, or if a second project wants to run the
gates unchanged. Revisit the warn/block defaults after a month of use.
