# Tasks: Start the range gate when the gates began

## 1. Implementation

- [x] 1.1 Resolve the commit that introduced `harness/gates/commit-msg.sh`.
- [x] 1.2 Advance the range base to it when the requested base is an ancestor.
- [x] 1.3 Leave ordinary pushes and pull requests unchanged.

## 2. Verification

- [x] 2.1 `bash harness/gates/selftest.sh` (18 passed, 0 failed).
- [x] 2.2 `bash harness/gates/ci.sh 87cc59e` exits 0 on the `v0.2.0` promotion range.
- [x] 2.3 A non-compliant commit after the introduction still blocks.

## 3. Documentation

- [x] 3.1 Record the baseline rule in `harness/process.md`.
- [x] 3.2 Record the user-facing fix in `CHANGELOG.md` under `0.2.1`.
