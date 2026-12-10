# Roadmap

## Introduction

The development of Perpend is guided by a long-term vision rather than a collection of isolated features. Every milestone represents a stage in the project's evolution, where each new capability builds upon a stable and well-understood foundation.

The roadmap exists to communicate direction, not deadlines. It explains where the project is heading and why each milestone matters, while leaving room for continuous refinement as the project grows.

---

## Phase I — Foundation

**Goal:** Build a reliable, understandable, and maintainable foundation.

This phase establishes the architectural principles that define Perpend. Rather than focusing on adding features quickly, the priority is creating a configuration that is easy to read, easy to extend, and enjoyable to maintain.

Key milestones include:

- Project architecture
- Native LSP
- Treesitter
- Formatting and linting
- Diagnostics
- Telescope navigation
- Keymap architecture
- Documentation (Perpend Handbook)

The completion of this phase marks the point where Perpend becomes a software project instead of simply a personal configuration.

---

## Phase II — Developer Productivity

**Goal:** Improve the daily development experience while preserving simplicity.

With a solid foundation in place, the next step is providing tools that increase productivity without sacrificing simplicity.

Areas of focus include:

- Git integration (gitsigns.nvim + vim-fugitive)

Additional productivity tools (terminal integration, session persistence, debugging, task runners, testing) are documented as integration patterns in the Handbook rather than included by default. This decision reflects Perpend's commitment to minimalism: only plugins that most developers need most of the time are included. Users who need additional functionality can follow the documented patterns to extend their configuration.

Every addition must continue following the architectural principles established during Phase I.

---

## Phase III — User Experience

**Goal:** Create a polished and cohesive editing experience.

Once the core workflow is complete, attention shifts toward the overall user experience.

Areas of focus include:

- Dashboard
- Statusline
- Notifications
- Which-Key integration
- Startup experience
- User interface consistency

Session persistence is not a Phase III deliverable. It remains a documented integration pattern (N-012) rather than a default feature, consistent with Phase II's minimalism decision (M-009).

This phase focuses on making Perpend feel intuitive, predictable, and pleasant to use every day.

---

## Phase IV — Release & Distribution

**Goal:** Prepare Perpend for public adoption.

With the architecture and user experience established, the project can focus on distribution and accessibility.

Areas of focus include:

- Installation experience
- Framework-aware language servers (Vue, Svelte, Astro, MDX) and a "missing server" install hint, so Perpend can handle any JS framework
- Repository organization
- Release process
- Documentation improvements
- Versioning
- Community onboarding

The first public release represents the transition from a personal project to an open-source software project.

---

## Phase V — Continuous Evolution

**Goal:** Sustain long-term quality and maintainability.

Software is never truly finished. This phase represents the ongoing evolution of Perpend as new ideas, technologies, and community contributions emerge.

Areas of focus include:

- Architecture Decision Records (ADRs)
- Performance improvements
- Documentation updates
- Plugin research
- Community feedback
- Future releases

Growth should always preserve the principles that define the project.

---

## Success Criteria

The success of Perpend is not measured by the number of installed plugins or implemented features.

Instead, the project is considered successful when:

- The architecture remains easy to understand.
- Every component has a clearly defined responsibility.
- Documentation accurately reflects the implementation.
- New contributors can quickly understand the project.
- Simplicity is preserved as the project grows.
- New features strengthen the architecture instead of increasing complexity.

These principles serve as the project's definition of quality.

---

## Current Status

Perpend has completed **Phase III — User Experience** and is currently working on **Phase IV — Release & Distribution**.

Phases I and II established the architecture, documentation, and core development workflow:

- Project architecture and layered organization
- Native LSP with servers on `$PATH` (ADR-004)
- Treesitter provider subsystem (ADR-003)
- Formatting and linting via conform and nvim-lint
- Diagnostics
- Telescope navigation
- Keymap architecture (ADR-001)
- Git integration via gitsigns.nvim and vim-fugitive
- Perpend Handbook, complete with Style Guide, Folder Structure, Plugin Guidelines, Milestones, Research Notes, Agent Guide, and Integration Patterns
- Startup smoke test (`scripts/smoke.sh`)

Phase III delivered a cohesive editing experience:

- Dashboard replacement via snacks.nvim (N-013)
- Enhanced statusline via lualine.nvim (N-014)
- Notification system with LSP progress reporting (N-015)
- Which-Key enabled for buffer-local keymap discovery (N-016)
- UI consistency through a colorscheme switcher (N-017)

Phase III is complete as of 2026-11-15. The remaining interactive checks in the OpenSpec change sets are manual UI confirmations and are tracked there.

**Phase IV — Release & Distribution** is now current. Work completed so far:

- Framework-aware language servers for Vue, Svelte, Astro, and MDX (N-024)
- Bash language server and shellcheck ownership (N-026)
- One-time missing-server install hint on matching filetypes
- Installation and update scripts (`install.sh`, `update.sh`)
- Semantic versioning, a `VERSION` file, `:PerpendVersion`, and a documented release process (ADR-006, N-027)
- A branching model that keeps `main` release-only and `dev` as the integration branch (ADR-007)
- Contributor onboarding: `CONTRIBUTING.md`, issue and pull request templates, and CI

`v0.1.0` was published on 2026-12-02 and `v0.2.0` on 2026-12-10, followed by `v0.2.1`, which fixed
the CI range gate for the first harness-era promotion. Contributor onboarding is documented in
`CONTRIBUTING.md`, with issue and pull request templates; CI runs the same checks the guide asks
contributors to run. The first release record is `openspec/changes/first-release-plan.md`.

---

## Looking Ahead

The roadmap is intentionally designed to evolve over time. As new ideas emerge and the project matures, future milestones may change, but the philosophy behind them should remain constant.

Perpend is never truly finished.

Each release is another step toward a clearer, more maintainable, and more enjoyable development environment.
