# Design: Start the range gate when the gates began

## Context

`ci.sh <base>` lists `base..HEAD` and runs `commit-msg.sh` for every commit. CI supplies the push
"before" SHA or the pull request base SHA. A `main` promotion fast-forwards from the previous
release, so the base legitimately predates the harness.

## Decision

Detect the commit that first added `harness/gates/commit-msg.sh`. If the requested base is an
ancestor of that commit, use the introduction commit as the base.

The detection is derived from history, not a hardcoded SHA or date:

```bash
gates_intro="$(git log --format=%H --diff-filter=A -- harness/gates/commit-msg.sh | tail -n 1)"
```

`git log` walks newest first, so `tail -n 1` returns the oldest addition.

## Alternatives Considered

- **Hardcode the introduction SHA.** Simple, but it breaks if the harness is moved or the repository
  is forked from a different point. History is the authoritative source.
- **Skip the gate job on `main` pushes.** Loses validation exactly when a release is promoted and
  hides future regressions on `main`.
- **Compare author dates to a cutoff.** Dates are not monotonic and are not tied to when the rule
  existed.
- **Warn instead of block for old commits.** Leaves the red check in place and weakens the gate for
  every commit until someone tunes the cutoff.

## Risks

- A commit after the introduction with a deliberately malformed message still blocks: the self-test
  asserts this, and the range only advances past commits that predate the gate file.
- If `harness/gates/commit-msg.sh` is ever deleted and re-added, the oldest addition wins, which
  keeps the most conservative valid baseline.
- Repositories with shallow history may not contain the introduction commit; the lookup then returns
  nothing and the previous behavior is preserved.

## Testing Strategy

- `harness/gates/selftest.sh` builds a fixture where a long-subject commit precedes the file that
  introduces the gate. The range check must pass with the branch base, and a further long-subject
  commit after the introduction must still fail.
- Re-run the `v0.2.0` reproduction: `bash harness/gates/ci.sh 87cc59e` on `main` must exit 0.
