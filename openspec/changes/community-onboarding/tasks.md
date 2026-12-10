# Tasks: Community Onboarding

## 1. Change set

- [ ] 1.1 Add `openspec/changes/community-onboarding/{proposal,design,tasks}.md` and `.openspec.yaml`
- [ ] 1.2 Pass `bash harness/gates/core/change-lint.sh openspec/changes/community-onboarding`

## 2. Guide and templates

- [ ] 2.1 Add `CONTRIBUTING.md`
- [ ] 2.2 Add `.github/PULL_REQUEST_TEMPLATE.md`
- [ ] 2.3 Add `.github/ISSUE_TEMPLATE/bug_report.yml`
- [ ] 2.4 Add `.github/ISSUE_TEMPLATE/feature_request.yml`
- [ ] 2.5 Add `.github/ISSUE_TEMPLATE/config.yml`
- [ ] 2.6 Add `CODE_OF_CONDUCT.md` (Contributor Covenant 2.1)
- [ ] 2.7 Add a Contributing section to `README.md`

## 3. Verification

- [ ] 3.1 `bash harness/gates/pre-commit.sh --all`
- [ ] 3.2 `bash scripts/check-conventions.sh`
- [ ] 3.3 `bash scripts/check-journal.sh`
- [ ] 3.4 `bash scripts/verify-release.sh --consistency`
- [ ] 3.5 `actionlint .github/workflows/ci.yml`
- [ ] 3.6 `bash harness/gates/selftest.sh`
- [ ] 3.7 `bash scripts/smoke.sh`

## 4. Documentation

- [ ] 4.1 Update the Phase IV status in `README.md`
- [ ] 4.2 Update the Phase IV status in `docs/handbook/roadmap.md`
- [ ] 4.3 Update the file trees in `docs/handbook/folder-structure.md` and `harness/process.md`
- [ ] 4.4 Update `AGENTS.md` where-things-live for the templates
- [ ] 4.5 Add `CHANGELOG.md` entries

## 5. Repository cleanup

- [ ] 5.1 Delete the merged remote branches `BashServer` and `feature/phase-iii-user-experience`
