# Proposal: Remove the smear cursor particles

## Why

The smear cursor draws a red particle trail in addition to the animated cursor. The effect is
distracting and competes with the cursor for attention. The configuration also carries a full
particle tuning block that only matters while particles are enabled.

## What Changes

- Comment out `particles_enabled` so the plugin's default (`false`) applies.
- Comment out the particle tuning block and keep it as a record of the previous setup.
- Comment out the overrides that are fine at the plugin defaults (`particles_max_num`, `stiffness`,
  `trailing_stiffness`, `distance_stop_animating`) while keeping them ready to restore.
- Keep the remaining trail overrides (`damping = 0.65` and the insert-mode values) for a more elastic
  smear.
- Record the user-facing change in `CHANGELOG.md`.

## Non-goals

- Changing the smear color or the plugin version.
- Removing the cursor animation itself.
- Adding an automated test for a visual preference.

## Impact

- The cursor trail no longer emits particles.
- Most trail options use the plugin defaults; `damping` stays softer for a more elastic trail.
- The commented block is inert and kept for a future particle experiment.

## Principles

- Minimal change: remove the effect and keep the animation.
- Preserve the previous tuning as a comment rather than deleting the history.
