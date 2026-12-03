# Exemplar: the change is not done until the docs move

Commit: `e3412e9` — `feat(lsp): add Markdown and JSON servers, widen filetype coverage`

## Context

Adding two servers and correcting filetype lists changes what Perpend supports, what users must
install, and what the health check reports. Each of those is described somewhere else.

## The change

Six files in one commit:

| File | Why it moved |
| ---- | ------------ |
| `lua/config/lsp.lua` | the behavior |
| `README.md` | the install requirements and server table |
| `AGENTS.md` | the agent-facing server inventory |
| `docs/handbook/folder-structure.md` | the LSP section |
| `docs/handbook/research-notes.md` | N-028 records the investigation |
| `CHANGELOG.md` | the release record |

## Why this is the standard

- The diff is reviewable as one idea, not one file.
- The research note preserves evidence (why `mdx` was dropped, why `marksman` is narrowed) so the
  next contributor does not repeat the investigation.
- The commit body names the observable change and the document set that follows from it.

## What a weaker version looks like

A code-only commit, then a second `docs: update LSP table` commit days later. That is how drift
starts: between the two commits, the repository describes behavior it no longer has.
