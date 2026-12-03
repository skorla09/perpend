# Review

> Reject the change, not the author.

Run this before declaring work complete, and when reviewing a diff produced by another agent.
The gates in `harness/gates/` enforce the mechanical rules. The items below are the judgment calls a
human still owns.

---

## Reject if

1. **Behavior changed without a record.** A behavior change with no change set, no ADR, and no
   research note cannot be traced. Ask which artifact authorized it.

2. **Docs lag the code.** If the commit changes what a user or maintainer observes, the describing
   document must change in the same commit. `Docs: none` is valid only when nothing observable changed.

3. **Scope is larger than the problem.** Unrelated files, drive-by reformatting, or a second fix
   smuggled into the diff. Split it.

4. **Dead weight is preserved or unexplained.** Disabled config stays only with a reason. A no-op
   config file is deleted, not kept.

5. **A dependency arrives without a case.** Name the problem it solves and why the existing tools
   cannot. "Popular" is not a case.

6. **Portability is assumed.** Hardcoded absolute paths, a shell or binary that may not exist, or
   behavior verified on only one platform. State the platforms tested.

7. **The commit explains what, not why.** The body should describe the previous failure mode and the
   reasoning. A restatement of the diff is noise.

8. **A testable bug class has no test.** If a regression could be caught by the smoke test or a
   headless assertion, add it in the same commit.

9. **History is asserted, not shown.** No claim that something was decided, tried, or abandoned
   without a verifiable artifact. Say "I could not verify this."

---

## The five questions

1. What problem does this solve, and was it reproduced?
2. What is the smallest change that solves it?
3. What was verified, and what would catch a regression?
4. What did the author change their mind about, and is that recorded?
5. Could the next reader explain this without asking?
