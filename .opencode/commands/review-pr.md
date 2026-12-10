---
description: Review a pull request or the current branch against Perpend's rules and contract
agent: reviewer
subagent: true
---

Review the change described below. Follow the review protocol in your
instructions.

Target: $ARGUMENTS

If the target is empty, review the current branch against `dev`
(`git diff dev...HEAD`) plus any uncommitted changes. Feature branches
integrate into `dev`; `main` is release-only (ADR-007).
