# Proposal: Start the range gate when the gates began

## Why

`harness/gates/ci.sh` validates every commit between a base revision and `HEAD`. CI passes the
previous tip of the pushed branch as the base. On a release promotion that fast-forwards `main`
from one release to the next, the range contains every commit `dev` accumulated since the previous
release — including commits written before the gates existed.

The `v0.2.0` promotion failed this way: `749b2af` has an 82-character subject from 2026-12-01, and
the commit-message gate was introduced on 2026-12-07. The commit cannot be corrected without
rewriting published history, so the first harness-era promotion was red for a rule it could never
have followed.

## What Changes

- When the base revision is an ancestor of the commit that introduced `harness/gates/commit-msg.sh`,
  start the range at that commit instead.
- Cover both behaviors in `harness/gates/selftest.sh`: a legacy commit before the introduction is
  skipped, and a non-compliant commit after it still blocks.
- Record the behavior in `harness/process.md`.

## Non-goals

- Rewriting history or moving the `v0.2.0` tag.
- Weakening any gate for commits written after it was introduced.
- Changing how pull requests or ordinary branch pushes are checked.

## Impact

- A promotion range that crosses the harness introduction now starts at the introduction, so the
  gate judges only commits that could have known the rules.
- Ordinary pushes and pull requests are unchanged: their base is already after the introduction.
