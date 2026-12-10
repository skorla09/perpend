# Tasks: Community Onboarding

## 1. Change set

- [x] 1.1 Add `openspec/changes/community-onboarding/{proposal,design,tasks}.md` and `.openspec.yaml`
- [x] 1.2 Pass `bash harness/gates/core/change-lint.sh openspec/changes/community-onboarding`

## 2. Guide and templates

- [x] 2.1 Add `CONTRIBUTING.md`
- [x] 2.2 Add `.github/PULL_REQUEST_TEMPLATE.md`
- [x] 2.3 Add `.github/ISSUE_TEMPLATE/bug_report.yml`
- [x] 2.4 Add `.github/ISSUE_TEMPLATE/feature_request.yml`
- [x] 2.5 Add `.github/ISSUE_TEMPLATE/config.yml`
- [x] 2.6 Add `CODE_OF_CONDUCT.md` (Contributor Covenant 2.1)
- [x] 2.7 Add a Contributing section to `README.md`

## 3. Verification

- [x] 3.1 `bash harness/gates/pre-commit.sh --all`
- [x] 3.2 `bash scripts/check-conventions.sh`
- [x] 3.3 `bash scripts/check-journal.sh`
- [x] 3.4 `bash scripts/verify-release.sh --consistency`
- [x] 3.5 `actionlint .github/workflows/ci.yml`
- [x] 3.6 `bash harness/gates/selftest.sh`
- [x] 3.7 `bash scripts/smoke.sh`

## 4. Documentation

- [x] 4.1 Update the Phase IV status in `README.md`
- [x] 4.2 Update the Phase IV status in `docs/handbook/roadmap.md`
- [x] 4.3 Update the file trees in `docs/handbook/folder-structure.md` and `harness/process.md`
- [x] 4.4 Update `AGENTS.md` where-things-live for the templates
- [x] 4.5 Add `CHANGELOG.md` entries

## 5. Repository cleanup

- [x] 5.1 Delete the merged remote branches `BashServer` and `feature/phase-iii-user-experience`
