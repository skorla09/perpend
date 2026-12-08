# REVIEW JOURNAL

> **Establish the reference.**
> **Build with intention.**
> **Leave the workshop better than you found it.**

This directory records review findings and how they were resolved.

A release tag records what shipped. `CHANGELOG.md` records what users see. An ADR records why a lasting decision was made. The journal records the smaller, sharper question a reviewer asks: what was wrong in a change, what fixed it, and where.

## Scope

Write an entry when a review finds something that is not merely cosmetic:

- a correctness bug or a regression,
- a rule from `AGENTS.md` or an ADR that the change violates,
- a user-visible behavior change that is undocumented,
- a behavior the change alters without a test.

Do not journal typos, formatting, or anything `stylua`, ShellCheck, or CI already reports. Do not duplicate the changelog: the changelog describes the release, the journal describes the review.

## Naming

```text
docs/journal/YYYY-MM-DD-<slug>.md
```

One file per pull request, named for the date the review was completed and a short kebab-case slug, for example `2026-12-07-telescope-keymap-desc.md`. A review that predates its pull request uses the date it was written.

## Format

Each file starts with a title, then one `##` section per finding. Copy `TEMPLATE.md` and repeat the section for each finding. Every section needs the fields below; `scripts/check-journal.sh` runs in CI and rejects files that do not match.

```markdown
# 2026-12-07 — Telescope keymap lost its desc

## <leader>ff vanished from Which-Key

- **PR:** #14
- **Status:** applied
- **Severity:** medium
- **Commit:** 4f2a1c9
- **Rule:** ADR-001
- **Finding:** `<leader>ff` was registered without a `desc`, so it vanished from Which-Key.
- **Fix:** added `desc = "Find files"` to the mapping.
- **Where:** `lua/keymaps/find/telescope.lua:8` (`M.setup`)
- **Verified:** `bash scripts/smoke.sh`
```

| Field | Meaning |
| --- | --- |
| `PR` | Pull request number, or `none` for a review before a PR exists |
| `Status` | `proposed`, `applied`, or `rejected` |
| `Severity` | `low`, `medium`, or `high` |
| `Commit` | Required when `Status` is `applied`; the SHA of the commit that applies the fix |
| `Rule` | The `AGENTS.md` section or ADR the finding relates to |
| `Finding` | What was wrong and why it matters |
| `Fix` | The smallest change that resolves it |
| `Where` | `` `path:line` `` at the time of the fix, plus the function or section |
| `Verified` | The command or check that proves the fix |

Line numbers are a snapshot. Pair them with the symbol name so the entry stays useful after the file moves.

## Who writes it

The reviewer agent (`/review-pr`) returns journal entries with its findings. The maintainer applies the fix, then sets `Status` to `applied`, records the fix commit's SHA in `Commit`, and commits the entry in a follow-up commit. The entry cannot carry the SHA of the commit that contains it, because a commit's hash depends on its contents.

A rejected finding stays in the journal with `Status: rejected` and the reason in `Fix`.

## Authority

The journal is a record, not a gate. CI validates its shape; reviewers and maintainers decide whether a finding is real. When a finding changes a lasting decision, record that decision as an ADR and link it here.
