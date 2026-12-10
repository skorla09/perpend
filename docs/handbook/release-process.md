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

The version on `dev` carries a `-dev` suffix, such as `0.2.0-dev`. The suffix marks development state rather than a release. `main` never carries the suffix: the release step removes it, and `dev` returns to the next development version after the release is published.

`scripts/verify-release.sh` checks that `VERSION`, `CHANGELOG.md`, `lazy-lock.json`, and the tag agree. It has three modes: `--consistency` for CI, `--pre-tag` on `dev` before promotion, and the default full check on `main` after tagging. It automates the checks only: creating the commit and the tag stays a deliberate manual step.

---

# BRANCHING MODEL

Perpend separates integration from release (ADR-007).

| Branch | Role | Version |
| ------ | ---- | ------- |
| `main` | Release-only. Every commit belongs to a release. Protected; no direct commits. | Released `X.Y.Z` |
| `dev` | Integration. Newest development state; the base and merge target for contributions. | `X.Y.Z-dev` |
| `feature/*`, `fix/*`, `docs/*` | Short-lived, created from `dev`, merged back into `dev`. | Inherited |
| `hotfix/*` | Short-lived, created from `main` when a released defect cannot wait. | Released `X.Y.Z` |

`main` advances only by fast-forwarding to a finalized `dev` state. A change reaches users through a release, never by being merged.

Tags are the releases. There are no permanent release branches. A patch release is tagged from `main` after the hotfix merges.

`install.sh` and `update.sh` default to `main`, so the documented install path always resolves to the latest release. Set `REPO_REF` to install a specific release, or `dev` to try the unreleased state:

```bash
REPO_REF=v0.1.0 bash install.sh
REPO_REF=v0.1.0 bash update.sh
REPO_REF=dev bash install.sh
```

Pinning is the supported way to hold a known state. The updater's dry run shows what a pinned update would change.

A user who installed `REPO_REF=dev` is moved back to the latest release by a default `update.sh`. That is intended: unreleased state is a preview, not a supported track.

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

The release commit is made on `dev`, so `main` can fast-forward to a state that was already tested in the branch where it was developed.

## 1. Prepare `dev`

```bash
git switch dev
git pull --ff-only
git status --short
```

The working tree must be clean. Merge pending feature branches into `dev` first.

## 2. Verify the configuration

```bash
bash scripts/smoke.sh
stylua --check .
```

Update plugins only when the release intends to include them. Run `:Lazy update`, then commit the resulting `lazy-lock.json` change with its reason (ADR-005).

## 3. Finalize the version on `dev`

Update `VERSION` and `CHANGELOG.md`:

- remove the `-dev` suffix or bump the number,
- move `Unreleased` entries under a new `## [X.Y.Z] - YYYY-MM-DD` heading,
- leave an empty `## [Unreleased]` section at the top for the next release.

Verify the finalized metadata before committing it:

```bash
bash scripts/verify-release.sh --pre-tag
```

This checks that `VERSION` is a release version, that `CHANGELOG.md` has exactly one dated heading for it with an empty `Unreleased` section, and that `lazy-lock.json` is valid with every plugin pinned to a commit.

```bash
git add VERSION CHANGELOG.md
git commit -m "release: v$(cat VERSION)"
git push origin dev
```

## 4. Promote `dev` to `main`

```bash
git switch main
git pull --ff-only
git merge --ff-only dev
```

The fast-forward records that the released state is exactly the tested `dev` state. If it fails, `main` has diverged: stop and investigate rather than forcing the merge.

## 5. Tag and push

```bash
git tag -a "v$(cat VERSION)" -m "Perpend $(cat VERSION)"
bash scripts/verify-release.sh
git push --atomic origin main "v$(cat VERSION)"
```

The full check requires the tag to be annotated, to point at `HEAD`, and to contain the same `VERSION`, and it requires the working tree to be clean. `--atomic` publishes the branch and the tag together or not at all, so the tag can never land without the release commit, or the other way around.

## 6. Verify the tagged installation

Install the tag into a temporary config and data directory:

```bash
TMP_ROOT="$(mktemp -d)"
export XDG_CONFIG_HOME="$TMP_ROOT" XDG_DATA_HOME="$TMP_ROOT/data"
NVIM_DIR="$TMP_ROOT/nvim" REPO_REF="v$(cat VERSION)" bash install.sh
nvim --headless \
  "+lua assert(require('config.version').get() == '$(cat VERSION)', 'version mismatch')" +qa
REPO_REF="v$(cat VERSION)" bash update.sh --dry-run
```

Confirm that Neovim starts, `:PerpendVersion` reports the tagged version, and the update path reports `Already up to date.`. Scoping both `XDG_CONFIG_HOME` and `XDG_DATA_HOME` keeps the installer's undo directory and the boot's plugins and parsers under `$TMP_ROOT`, not in your real `~/.local/share/nvim`. Delete `$TMP_ROOT` afterward.

## 7. Publish the release

Create a GitHub release from the tag in the web interface. Paste the changelog entry as the notes and leave GitHub's "Generate release notes" option disabled; commit-derived notes are not release notes.

## 8. Return `dev` to development

```bash
git switch dev
# set VERSION to the next development version, for example 0.2.0-dev
git add VERSION
git commit -m "chore: begin X.Y.Z development"
git push origin dev
```

`main` now sits one commit behind `dev`. That is expected: the next release fast-forwards it again.

---

# HOTFIXES

A fix that cannot wait for the next `dev` cycle starts from `main`, because `dev` may contain unreleased work. It follows the release checklist with a `PATCH` bump.

1. Create the branch from the released state:

   ```bash
   git switch main
   git pull --ff-only
   git switch -c hotfix/X.Y.Z
   ```

2. Apply the fix, bump `PATCH` in `VERSION`, and add the changelog entry under a new `## [X.Y.Z] - YYYY-MM-DD` heading. Commit it.

3. Fast-forward `main` to the hotfix branch, then tag, push, verify, and publish (steps 4–7 above).

4. Back-merge the release into `dev`:

   ```bash
   git switch dev
   git merge --no-ff main
   ```

   Resolve the `CHANGELOG.md` conflict by ordering entries newest first. The merge brings the released `VERSION` into `dev`; set it back to the next development version — for example `0.3.0-dev` if the next release is a minor one — and commit.

5. Delete the hotfix branch.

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

---

# CONTINUOUS INTEGRATION

`.github/workflows/ci.yml` runs on every push to `dev` and `main` and every pull request:

- **Lint and conventions** — `stylua --check`, ShellCheck, `scripts/check-conventions.sh`, and `scripts/check-journal.sh`.
- **Smoke test** — installs the pinned Neovim and tree-sitter versions, restores plugins from `lazy-lock.json`, and runs `scripts/smoke.sh`.
- **Installer** — installs the working tree into a temporary config directory, boots it headlessly with the restored plugin cache, and dry-runs the updater.

CI runs `scripts/verify-release.sh --consistency`, which checks the invariants that must hold on every commit: a valid `VERSION` (a `-dev` suffix is allowed), a `CHANGELOG.md` with an `Unreleased` section, and a lockfile whose entries are pinned. It does not require a release version or a tag; those checks run in the release checklist above.

CI is a safety net, not the release authority. A green run does not replace the manual verification steps.
