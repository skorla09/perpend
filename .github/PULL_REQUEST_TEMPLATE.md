## Summary

<!-- What changed and why. State the previous failure mode if this is a fix. -->

## Related

- Issue: #
- Change set: `openspec/changes/<name>/` (M/L only)

## Type

- [ ] Bug fix
- [ ] Feature
- [ ] Documentation
- [ ] Tooling / CI
- [ ] Refactor

## Verification

<!-- List the commands you ran. CI runs the same checks. -->

- [ ] `bash scripts/smoke.sh`
- [ ] `stylua --check .`
- [ ] ShellCheck (`install.sh`, `update.sh`, `scripts/*.sh`, harness scripts)
- [ ] `bash scripts/check-conventions.sh`
- [ ] `bash scripts/check-journal.sh`
- [ ] `bash scripts/verify-release.sh --consistency`
- [ ] Harness gates (`bash harness/gates/pre-commit.sh --staged` or `--all`)

## Documentation

- [ ] README, handbook, roadmap, or changelog updated
- [ ] `Docs: none — <reason>` if nothing observable changed
- [ ] Journal entry added for non-cosmetic review findings

## Notes

<!-- Anything the reviewer should know. -->

- [ ] This pull request targets `dev`, not `main`.
