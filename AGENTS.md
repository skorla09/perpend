# Perpend — Agent Spine

> **Establish the reference. Build with intention. Leave the workshop better than you found it.**

Perpend is a minimal Neovim distribution built as a software-engineering learning project.
This file is the always-loaded entry point. Depth lives in the paths below; do not duplicate it here.

## Read order

1. Current implementation — what the project does
2. `docs/adr/` — what was decided, and why
3. `docs/handbook/` — philosophy, principles, roadmap
4. Current upstream documentation — what the technology does now
5. This file — how to operate

If two sources conflict, stop and investigate. Do not silently pick one.

## Protocol

Classify the task first: **S** (typo, format, dead config), **M** (behavior change), **L** (new
runtime subsystem, dependency, architecture, release). Full rules: `harness/canon/protocol.md`.

1. **Context** — phase, objective, principles, ADRs, current implementation.
2. **Recon** — inspect the code first, verify upstream docs second. Memory is a hypothesis.
3. **Record** — findings to a research note, decisions to an ADR; never mix them.
4. **Specify** — M/L: proposal → design → tasks before code.
5. **Implement small** — root cause, smallest diff, delete dead weight.
6. **Verify** — smoke test, headless assertions, real-project checks.
7. **Document in the same commit** — README/AGENTS/handbook/roadmap move with behavior.
8. **Commit and integrate** — conventional message; body explains the failure mode and why;
   feature → `dev`; `main` is release-only (ADR-007).

## Non-negotiables

- Never commit directly to `main`.
- An M/L change needs a change set under `openspec/changes/` before implementation.
- Behavior changes move their documentation in the same commit. Use `Docs: none — <reason>` only when
  nothing observable changed.
- Never invent project history. Distinguish fact, inference, proposal, and unknown.
- Run the repository gates before committing: `harness/gates/pre-commit.sh --staged` (once installed).
- Stop and ask when authoritative sources conflict or the direction is materially ambiguous.

## Where things live

| Path | Contents |
| ---- | -------- |
| `harness/canon/` | runtime-agnostic protocol, review rubric, exemplars |
| `harness/project.md` | Perpend facts: plugins, LSP, keymaps, conventions, layout |
| `docs/adr/` | architectural decisions |
| `docs/handbook/` | philosophy, principles, roadmap, research notes, release process |
| `openspec/changes/` | active change sets (proposal, design, tasks) |
| `scripts/smoke.sh` | startup and behavior smoke test |

## Project facts

Neovim 0.12+, lazy.nvim, no Mason, native `vim.lsp.enable()`, Lua indented with two spaces.
The current phase is **IV — Release & Distribution**. The full inventory and conventions are in
`harness/project.md`; the roadmap is authoritative for scope.

## Before declaring done

- Did I establish the reference before deciding?
- Is the diff the smallest change that solves the real problem?
- Did the docs move with the behavior?
- Is the verification something a regression would fail?
- Could the next reader explain this without asking?
