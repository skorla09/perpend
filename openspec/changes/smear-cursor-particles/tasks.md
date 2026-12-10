# Tasks: Remove the smear cursor particles

## 1. Implementation

- [x] 1.1 Comment out `particles_enabled` in `lua/config/smear-cursor.lua`
- [x] 1.2 Comment out the particle tuning block
- [x] 1.3 Comment out `particles_max_num`, `stiffness`, `trailing_stiffness`, and `distance_stop_animating`
- [x] 1.4 Keep the `damping` and insert-mode overrides

## 2. Verification

- [x] 2.1 `bash scripts/smoke.sh` (asserts the resolved plugin config has particles disabled)
- [x] 2.2 `bash harness/gates/pre-commit.sh --staged`
- [ ] 2.3 Manual: move the cursor in normal and insert mode; confirm the trail is visible

> The smoke test covers the particle flag headlessly. The visual trail still requires an interactive
> session.

## 3. Documentation

- [x] 3.1 Add the `CHANGELOG.md` entry
