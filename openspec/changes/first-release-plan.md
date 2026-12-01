# First Release Plan — v0.1.0

**Status:** Paused — 2026-11-30

**Resume from:** `main` at `af617ed` (PR #2 merged)

**Scope:** Publish the first tagged Perpend release, then return `main` to development.

This document is the handoff point. It records what is complete, what remains, and the exact sequence for finishing the first release.

---

# CURRENT STATE

Phase IV — Release & Distribution is current. The release infrastructure is merged into `main`. No tag exists yet, and `VERSION` still reads `0.1.0-dev`.

## Completed in Phase IV

- Installation and update scripts (`install.sh`, `update.sh`), including `REPO_REF` pinning.
- Framework-aware language servers for Vue, Svelte, Astro, and MDX (N-024).
- Bash language server and shellcheck ownership (N-026).
- One-time missing-server install hint.
- Semantic versioning and release process (ADR-006, N-027).
- `VERSION`, `CHANGELOG.md`, and `:PerpendVersion`.
- Two-space Lua indentation enforced by `stylua.toml`.

## Verified at the pause

- `bash scripts/smoke.sh` passes.
- `stylua --check .` passes.
- `git status` is clean on `main`.
- Local install, pinned-tag install, and updater dry run were tested before the merge.

## Remaining

1. Cut and publish `v0.1.0` (this plan).
2. Community onboarding.
3. Optional: CI for the smoke test and StyLua check.

---

# DECISIONS ALREADY MADE

- Semantic Versioning 2.0.0; annotated `v`-prefixed tags from `main` (ADR-006).
- `VERSION` is the source of truth; a tag must match `v$(cat VERSION)`.
- `CHANGELOG.md` follows Keep a Changelog 1.1.0.
- Before `1.0.0`, minor releases may contain breaking changes; the changelog must say so.
- Releases use a manual checklist; no release automation yet.
- Lua uses two spaces; tabs are not used.
- The first release is `0.1.0`, not `1.0.0`, because the configuration surface is still in initial development.

---

# NEXT STEP — CUT v0.1.0

## 1. Refresh `main`

```bash
git switch main
git pull --ff-only
git status --short
```

The working tree must be clean.

## 2. Run the final checks

```bash
bash scripts/smoke.sh
stylua --check .
```

Do not continue if either command fails.

## 3. Set the release version and changelog

- Change `VERSION` to `0.1.0`.
- In `CHANGELOG.md`, move the `Unreleased` entries under a new heading:
  `## [0.1.0] - YYYY-MM-DD` using the actual release date.
- Leave an empty `## [Unreleased]` section at the top.

## 4. Commit and tag

```bash
VERSION=0.1.0
git add VERSION CHANGELOG.md
git commit -m "release: v$VERSION"
git tag -a "v$VERSION" -m "Perpend $VERSION"
git push origin main
git push origin "v$VERSION"
```

Confirm the tag points at the release commit:

```bash
git show --stat "v$VERSION"
```

## 5. Publish the GitHub release

Create a release from the `v0.1.0` tag and use the changelog entry as the notes.

`gh` is not installed locally; use the GitHub web interface or install the CLI first.

## 6. Verify the published artifact

Install the tag into a temporary configuration directory:

```bash
NVIM_DIR="$(mktemp -d)/nvim" REPO_REF=v0.1.0 bash install.sh
```

Confirm that Neovim starts, `:PerpendVersion` reports `0.1.0`, and the pinned updater sees no unexpected changes:

```bash
REPO_REF=v0.1.0 bash update.sh --dry-run
```

## 7. Resume development

- Change `VERSION` to the next development version, for example `0.2.0-dev`.
- Confirm `CHANGELOG.md` has an empty `Unreleased` section.
- Commit and push:

```bash
git add VERSION
git commit -m "chore: begin 0.2.0 development"
git push origin main
```

---

# DEFINITION OF DONE

- [ ] `v0.1.0` is an annotated tag on a commit in `main`.
- [ ] The GitHub release for `v0.1.0` is published.
- [ ] Installing `REPO_REF=v0.1.0` reports version `0.1.0` and passes the smoke test.
- [ ] `REPO_REF=v0.1.0 bash update.sh --dry-run` shows no unexpected changes.
- [ ] `main` returns to `0.2.0-dev` after the release.
- [ ] `CHANGELOG.md` contains the `0.1.0` section and an empty `Unreleased` section.

---

# AFTER THE RELEASE — COMMUNITY ONBOARDING

The remaining Phase IV work:

- Add `CONTRIBUTING.md` with setup, branch, commit, and verification guidance.
- Add GitHub issue templates and a pull request template.
- Add a short Contributing section to the README.
- Decide whether to adopt a code of conduct.
- Clarify the purpose of `origin/dev`. The release process currently assumes `main` plus short-lived feature branches; a permanent `dev` branch either needs a documented role or should be removed.
- Consider CI that runs `bash scripts/smoke.sh` and `stylua --check .`.

---

# OPEN QUESTIONS FOR RESUME

- Confirm `0.1.0` as the first release rather than `1.0.0`.
- Confirm the release date used in `CHANGELOG.md`.
- Confirm that the first release happens before community onboarding (current plan: yes).
- Decide what `origin/dev` is for.

---

# REFERENCES

- `docs/handbook/release-process.md` — release checklist.
- `docs/adr/006-semantic-versioning.md` — versioning decision.
- `docs/handbook/research-notes.md` N-027 — versioning research.
- `openspec/changes/release-versioning/` — implementation record.
- `CHANGELOG.md` — pending `Unreleased` entries.
- `VERSION` — current development version.
