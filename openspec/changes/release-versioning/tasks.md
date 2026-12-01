# Tasks: Release Process and Versioning

## 1. Implementation

- [x] 1.1 Add `VERSION` with a semantic version string
- [x] 1.2 Add `REPO_REF` support to `install.sh`
- [x] 1.3 Copy and report `VERSION` in `install.sh` and `update.sh`
- [x] 1.4 Add `lua/config/version.lua` and the `:PerpendVersion` command
- [x] 1.5 Load `config.version` from `lua/config/lazy.lua`
- [x] 1.6 Add `CHANGELOG.md` in Keep a Changelog form

## 2. Verification

- [x] 2.1 Assert `VERSION` and `:PerpendVersion` in `scripts/smoke.sh`
- [x] 2.2 Run `bash scripts/smoke.sh`
- [x] 2.3 Run `stylua --check .`
- [x] 2.4 Run `bash -n install.sh update.sh`
- [x] 2.5 Install a local checkout into a temporary `NVIM_DIR` and verify the version output
- [x] 2.6 Run `update.sh --source . --dry-run` against the temporary installation

## 3. Documentation

- [x] 3.1 Add ADR-006 for semantic versioning and releases
- [x] 3.2 Add the Release Process chapter and Handbook reading-order entry
- [x] 3.3 Add research note N-027
- [x] 3.4 Update README installation, update, versioning, and project structure
- [x] 3.5 Update `AGENTS.md`, folder structure, and roadmap status

## 4. Release Execution

- [x] 4.1 Merge the working branch into `main`
- [ ] 4.2 Confirm the first release version and update `VERSION` and `CHANGELOG.md`
- [ ] 4.3 Create and push the annotated tag
- [ ] 4.4 Publish the GitHub release and verify the tagged install
