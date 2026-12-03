# The Perpend Protocol

> **Establish the reference. Build with intention. Leave the workshop better than you found it.**

This is the runtime-agnostic definition of how work moves from request to release.
It is not a style guide. It is a sequence of artifacts and stop points.

`harness/project.md` holds what is specific to Perpend. This file holds what is not.

---

## Tiers

Classify the change before starting. The tier decides how much process it earns.

| Tier | Examples | Required |
| ---- | -------- | -------- |
| **S** | typo, formatting, dead config, single-doc fix | no change set; run formatter and smoke if Lua changes |
| **M** | behavior change in one subsystem, bug fix, new plugin option, tooling | OpenSpec change set + verification + docs |
| **L** | new runtime subsystem, dependency, architecture, phase completion, release process | M + ADR + explicit human sign-off |

If unsure between two tiers, choose the higher one and ask.

---

## The eight stages

1. **Context.** Read the roadmap, the active phase, the principles, and the ADRs that constrain the
   area. Exit when you can answer the context check: phase, objective, principles, ADRs, current
   implementation, files likely affected, verified constraints, unknowns, next step.

2. **Recon.** Inspect the implementation first and current upstream documentation second.
   Memory is a hypothesis, not evidence. Exit when the behavior is reproduced or the API is verified.

3. **Record.** Findings go to a numbered research note; decisions go to an ADR. Never mix them.
   Exit when a future reader can retrace the evidence.

4. **Specify.** M/L only: proposal (Why, What Changes, Non-goals, Impact, Principles) → design
   (Current State, Solution, Alternatives Considered, Risks, Testing Strategy) → tasks (≤2 h chunks,
   including verification and documentation). Exit when the non-goals are explicit.

5. **Implement small.** Fix the cause, not the symptom. Prefer deletion to preservation.
   Exit when the diff contains only what the problem requires.

6. **Verify.** Run the smoke test, add headless assertions for the bug class, and check real projects
   where behavior is environmental. Exit when you can name what a regression would fail.

7. **Document in the same commit.** A behavior change moves README, AGENTS.md, handbook, and roadmap
   with it. Exit when no document describes the old behavior.

8. **Commit and integrate.** `type(scope): imperative`. The body states the previous failure mode and
   why the new behavior is correct, with N-/ADR/URL references. Feature work integrates on `dev`;
   `main` is release-only. Exit when the commit is independently reviewable.

---

## Stop and ask

Stop instead of guessing when:

- two authoritative sources conflict;
- the roadmap and the implementation disagree;
- an ADR conflicts with the request;
- a foundational document would change;
- project history cannot be verified;
- external documentation is contradictory;
- version compatibility is uncertain;
- the task forces a materially different architecture.

Say which source conflicts and what you could not verify. An unanswered question is cheaper than an
invented answer.

---

## Anti-patterns

- Reading the docs instead of the code, or the code instead of the docs.
- A change set written after the implementation to justify it.
- One large commit that mixes behavior, refactor, and formatting.
- `Docs: none` when the behavior is user-visible.
- Extending scope because an adjacent improvement is visible.
