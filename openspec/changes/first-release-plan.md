# First Release Plan — v0.1.0

**Status:** Complete — 2026-12-02

**Scope:** Publish the first tagged Perpend release, then return `main` to development.

This document records how the first release was cut. The procedure itself lives in `docs/handbook/release-process.md`; it is not duplicated here.

---

# FINAL STATE

- `v0.1.0` is an annotated tag on `89553bb`, on `main`.
- The GitHub release was published from the tag on 2026-12-02.
- `main` returned to development at `87cc59e`; `VERSION` reads `0.2.0-dev`.
- `CHANGELOG.md` contains `## [0.1.0] - 2026-12-01` and an empty `## [Unreleased]` section.
- `dev` tracks `main` and is now the integration branch (ADR-007). `main` is release-only and branch-protected in the repository settings.

## Completed in Phase IV

- Installation and update scripts (`install.sh`, `update.sh`), including `REPO_REF` pinning.
- Framework-aware language servers for Vue, Svelte, Astro, and MDX (N-024).
- Bash language server and shellcheck ownership (N-026).
- One-time missing-server install hint.
- Semantic versioning and release process (ADR-006, N-027).
- `VERSION`, `CHANGELOG.md`, and `:PerpendVersion`.
- Two-space Lua indentation enforced by `stylua.toml`.
- Branching model separating integration (`dev`) from release (`main`) (ADR-007).

---

# DEFINITION OF DONE

- [x] `v0.1.0` is an annotated tag on a commit in `main`.
- [x] The GitHub release for `v0.1.0` is published.
- [x] Installing `REPO_REF=v0.1.0` reports version `0.1.0` and passes the smoke test.
- [x] `REPO_REF=v0.1.0 bash update.sh --dry-run` shows no unexpected changes.
- [x] `main` returns to `0.2.0-dev` after the release.
- [x] `CHANGELOG.md` contains the `0.1.0` section and an empty `Unreleased` section.

---

# FOLLOW-UP OBSERVED AFTER PUBLISHING

The published release notes were GitHub's generated "What's Changed" text rather than the changelog entry. The release description was not edited afterward. `release-process.md` step 7 now says to paste the changelog entry and leave "Generate release notes" disabled, so the next release does not repeat this.

---

# AFTER THE RELEASE — COMMUNITY ONBOARDING

**Status:** Addressed after the release; tracked by `openspec/changes/community-onboarding/`.

The remaining Phase IV work:

- Add `CONTRIBUTING.md` with setup, branch (`dev`), commit, and verification guidance.
- Add GitHub issue templates and a pull request template. Pull requests target `dev`.
- Add a short Contributing section to the README that points at `CONTRIBUTING.md`.
- Decide whether to adopt a code of conduct.
- Consider CI that runs `bash scripts/smoke.sh` and `stylua --check .`.
- Delete the merged remote branches `BashServer` and `feature/phase-iii-user-experience`.

---

# RESOLVED QUESTIONS

- **First release `0.1.0`, not `1.0.0`** — confirmed. The configuration surface is still in initial development.
- **Release date** — `2026-12-01` in the changelog; the GitHub release was published on `2026-12-02`.
- **Release before community onboarding** — confirmed; the release shipped first.
- **What `origin/dev` is for** — the integration branch for all development. `main` is release-only and advances by fast-forward promotion (ADR-007).

---

# REFERENCES

- `docs/handbook/release-process.md` — release checklist and branching model.
- `docs/adr/006-semantic-versioning.md` — versioning decision.
- `docs/adr/007-branching-model.md` — `main` release-only, `dev` integration.
- `docs/handbook/research-notes.md` N-027 — versioning research.
- `openspec/changes/release-versioning/` — implementation record.
- `CHANGELOG.md` — release history.
- `VERSION` — current development version.
