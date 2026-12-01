# RELEASE PROCESS

> **Establish the reference.**
> **Build with intention.**
> **Leave the workshop better than you found it.**

This chapter defines how Perpend is versioned and released.

A release is a promise that a named state of the configuration existed and can be installed again. The process exists to make that promise easy to keep.

---

# VERSIONING

Perpend follows [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html). `VERSION` at the repository root holds the current version, and `CHANGELOG.md` records what changed (ADR-006).

| Change | Version |
| ------ | ------- |
| Backward-incompatible change | `MAJOR` |
| New backward-compatible capability | `MINOR` |
| Backward-compatible fix | `PATCH` |

Annotated Git tags carry a `v` prefix and must match `VERSION`: a `VERSION` of `0.1.0` is tagged `v0.1.0`.

Before `1.0.0`, Perpend is in initial development. Minor releases may contain breaking changes. They are called out under `Changed` or `Removed` in the changelog, and users should read the entry before upgrading.

The version on `main` may carry a `-dev` suffix, such as `0.1.0-dev`. The suffix marks development state rather than a release; the release step removes it.

---

# BRANCHES AND TAGS

`main` is the release branch. Feature work happens on short-lived branches and merges into `main` before a release.

Tags are the releases. There are no permanent release branches. A patch release is tagged from `main` after the fix merges.

`install.sh` and `update.sh` default to `main`. Set `REPO_REF` to install or update to a tag:

```bash
REPO_REF=v0.1.0 bash install.sh
REPO_REF=v0.1.0 bash update.sh
```

Pinning is the supported way to hold a known state. The updater's dry run shows what a pinned update would change.

---

# CADENCE

Perpend releases when there is a reason to release, not on a calendar. A release is appropriate when:

- a roadmap milestone is complete,
- a user-facing capability has stabilized,
- a fix should reach users without waiting for the next milestone,
- or the accumulated changes are worth naming.

A release does not require every item in a phase to be complete. It requires the tree to be coherent, documented, and tested.

---

# RELEASE CHECKLIST

Complete the steps in order. Do not tag until every check passes.

## 1. Prepare the tree

```bash
git switch main
git pull --ff-only
git status --short
```

The working tree must be clean. Merge pending feature branches first.

## 2. Verify the configuration

```bash
bash scripts/smoke.sh
stylua --check .
```

Update plugins only when the release intends to include them. Run `:Lazy update`, then commit the resulting `lazy-lock.json` change with its reason (ADR-005).

## 3. Choose the version

Update `VERSION` and `CHANGELOG.md`:

- remove the `-dev` suffix or bump the number,
- move `Unreleased` entries under a new `## [X.Y.Z] - YYYY-MM-DD` heading,
- leave an empty `## [Unreleased]` section at the top for the next release.

## 4. Commit and tag

```bash
git add VERSION CHANGELOG.md
git commit -m "release: v$(cat VERSION)"
git tag -a "v$(cat VERSION)" -m "Perpend $(cat VERSION)"
git push origin main
git push origin "v$(cat VERSION)"
```

## 5. Publish the release

Create a GitHub release from the tag. Use the changelog entry as the notes; do not generate notes from commit messages.

## 6. Verify the published artifact

Install the tag into a temporary config directory:

```bash
NVIM_DIR="$(mktemp -d)/nvim" REPO_REF="v$(cat VERSION)" bash install.sh
```

Confirm that Neovim starts, `:PerpendVersion` reports the tagged version, and the update path sees no unexpected changes:

```bash
REPO_REF="v$(cat VERSION)" bash update.sh --dry-run
```

After verification, set `VERSION` to the next development version — for example `0.2.0-dev` — and commit it.

---

# HOTFIXES

A fix that cannot wait for the next scheduled release follows the same checklist with a `PATCH` bump.

Do not move or delete a published tag. If a release is unusable, publish a new patch version and mark the broken entry `[YANKED]` in the changelog.

---

# WHAT A RELEASE CONTAINS

A tag contains the entire repository. The installer copies the runtime surface:

- `init.lua`
- `lua/`
- `lsp/`
- `lazy-lock.json`
- `VERSION`

Documentation, scripts, and ADRs remain in the repository but are not copied into the Neovim configuration directory. The tag is still the record of the documentation that accompanied the release.

---

# RELATIONSHIP TO THE LOCKFILE

The tag pins the configuration; `lazy-lock.json` pins the plugins. Together they make an installation reproducible (ADR-005, ADR-006).

A plugin update belongs in a release. It is a visible dependency change, not an invisible side effect of launching Neovim.
