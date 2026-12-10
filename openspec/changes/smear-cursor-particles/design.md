# Design: Remove the smear cursor particles

## Current State

- `lua/config/smear-cursor.lua` enables particles and tunes the full particle set.
- The plugin defaults to `particles_enabled = false`.
- The current trail uses `stiffness = 0.8` and `damping = 0.95`.

## Solution

- Comment out `particles_enabled` so the plugin default applies and the stale `true` no longer runs.
- Comment out the particle tuning block, preserving it for a future re-enable.
- Comment out the overrides that do not need custom values (`particles_max_num`, `stiffness`,
  `trailing_stiffness`, `distance_stop_animating`); the plugin defaults apply.
- Keep `damping = 0.65` and the insert-mode overrides for a more elastic trail.

## Alternatives Considered

- **Delete the particle block and the default-equivalent overrides.** Rejected: the maintainer wants
  them kept so re-enabling particles is a matter of uncommenting, not reconstructing.
- **Set `particles_enabled = false` explicitly.** Rejected: commenting the line lets the plugin
  default rule and removes the stale `true` without adding a second source of truth.
- **Remove the trail overrides too.** Rejected: `damping` and the insert-mode values are deliberate
  and separate from the particle effect.

## Risks

- The commented particle block and the default-equivalent overrides are inert. They are intentional,
  documented dead config kept so a future experiment can restore the previous values.
- The trail feels different from the previous release: `damping` stays at 0.65 while stiffness and
  trailing stiffness fall back to the plugin defaults. This is intentional and noted in the changelog.
- No automated test covers the visual trail; verification is manual.

## Testing Strategy

- The smoke test asserts the resolved plugin config has particles disabled, so re-enabling them
  fails CI.
- Start Neovim, move the cursor in normal and insert mode, and confirm the trail remains.
- Run the harness gates.
