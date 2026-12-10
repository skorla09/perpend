# Contributing to Perpend

Thanks for helping. Perpend is a minimal Neovim distribution and a software-engineering learning
project: the editor is the medium, engineering is the objective. The standard is in
[`harness/process.md`](harness/process.md); this guide is the short path from a clone to a reviewed
pull request.

## Before you start

Read these in order:

1. [`README.md`](README.md) — what Perpend is and how it is installed.
2. [`docs/handbook/roadmap.md`](docs/handbook/roadmap.md) — the current phase and scope.
3. [`harness/process.md`](harness/process.md) — the protocol, review rubric, and project facts.
4. The ADRs that constrain the area you are changing (`docs/adr/`).

If two sources disagree, stop and ask in the issue before writing code.

## Setup

Requirements: Neovim 0.12+ (CI pins 0.12.6), git, tree-sitter-cli, a C compiler, and `curl`/`tar`.
The [Requirements](README.md#requirements) section has the details.

Clone and switch to the integration branch:

```bash
git clone https://github.com/skorla09/perpend.git ~/Projects/perpend
cd ~/Projects/perpend
git switch dev
```

For live development, symlink the checkout instead of copying it:

```bash
mv ~/.config/nvim ~/.config/nvim.bak.$(date +%Y%m%d-%H%M%S)
ln -s "$PWD" ~/.config/nvim
nvim
```

The symlink is the maintainer workflow. `install.sh` copies the runtime files and refuses a symlink
by design; use it to test the user-facing install, not to develop.

Install the repository hooks once per clone:

```bash
bash scripts/install-hooks.sh
```

## Branches

`main` is release-only and protected. `dev` is the integration branch and the base for every
change. Create a short-lived branch from `dev`:

```bash
git switch dev
git pull --ff-only
git switch -c fix/short-description
```

Use `feature/`, `fix/`, or `docs/`. Open the pull request against `dev`; never target `main`.

## Change sets

A behavior change in one subsystem, a bug fix, tooling, or a new plugin option is **M** and needs a
change set under `openspec/changes/<name>/`:

- `proposal.md` — Why, What Changes, Non-goals, Impact, Principles.
- `design.md` — Current State, Solution, Alternatives Considered, Risks, Testing Strategy.
- `tasks.md` — chunks of at most two hours, including verification and documentation.

A new runtime subsystem, dependency, architecture change, phase completion, or release process is
**L** and also needs an ADR and explicit human sign-off. A typo, formatting change, dead config, or
single-document fix is **S** and needs no change set. If you are unsure, choose the higher tier and
ask.

## Commits

Use `type(scope): imperative summary` with a subject of at most 72 characters. Allowed types:
`feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `chore`, `build`, `ci`, `release`.

The body explains the previous failure mode and why the change is correct, with `N-`, `ADR-`, or URL
references. A `feat` or `fix` commit without a body is rejected by the hook. Move the documentation
that describes the behavior in the same commit. If nothing observable changed, say so explicitly:

```text
Docs: none — <reason>
```

A behavior file with no change set needs `Change: none — <reason>`. Do not use either opt-out to
avoid writing a document or a change set that the change actually needs.

## Verify

Run the checks before every commit. CI runs the same set on every push and pull request.

| Check | Command |
| --- | --- |
| Smoke test | `bash scripts/smoke.sh` |
| Lua formatting | `stylua --check .` |
| Shell scripts | `shellcheck install.sh update.sh scripts/*.sh` |
| Harness scripts | `shellcheck -x -e SC1091 harness/gates/*.sh harness/gates/*/*.sh` |
| Conventions | `bash scripts/check-conventions.sh` |
| Journal shape | `bash scripts/check-journal.sh` |
| Release metadata | `bash scripts/verify-release.sh --consistency` |
| Staged gates | `bash harness/gates/pre-commit.sh --staged` |
| Whole tree | `bash harness/gates/pre-commit.sh --all` |
| Commit range | `bash harness/gates/ci.sh origin/dev` |
| Gate changes | `bash harness/gates/selftest.sh` |

`pre-commit.sh --staged` runs the branch, change-set, formatting, and smoke gates. CI skips the smoke
gate in the harness job because a separate job owns it. If a tool is missing, the gate prints a
warning and skips; install it before trusting a green run.

## Review

Non-trivial changes get a review pass with `/review-pr`. The reviewer is read-only and report-only:
it never edits, commits, tags, pushes, or comments on GitHub, and it is never a required status
check.

Findings that are not cosmetic are recorded in `docs/journal/`, one file per pull request, using
[`docs/journal/TEMPLATE.md`](docs/journal/TEMPLATE.md). Each `##` section is one finding and carries
the rule, the finding, the fix, the location, and a verification command. `Commit` records the SHA of
the fix commit, so the journal entry lands in the follow-up commit. The journal is a record, not a
gate.

## Pull requests

- Target `dev`.
- Keep one concern per pull request; split unrelated fixes.
- Use the pull request template and state what you verified.
- Link the issue or change set.
- Make CI pass. The reviewer's findings are advisory, but unresolved non-cosmetic findings belong in
  the journal.
- Keep the diff small. A root-cause fix with tests and docs is easier to review than a broad rewrite.

## Code of conduct

Participation is covered by the [Code of Conduct](CODE_OF_CONDUCT.md). Report unacceptable behavior
to the maintainer at skorla09@gmail.com.

## Releases

Releases are cut by the maintainer from `dev` to `main` following
[`docs/handbook/release-process.md`](docs/handbook/release-process.md). Contributors do not tag or
publish. A change reaches users through a release, not by being merged.

## Getting help

Open an issue with the bug report or feature request template. For a question about scope, ask
before opening a large pull request.
