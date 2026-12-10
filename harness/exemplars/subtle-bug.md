# Exemplar: model the state, not the symptom

Commit: `d2d7984` — `fix(lsp): give each missing-server hint its own statusline timer`

## Context

Two missing language servers produced two hints, but the second disappeared after a few seconds
instead of ten. The symptom looks like "the timeout is too short". The cause was one timer per
buffer: the first hint started the timer, and the second hint inherited its remaining time.

## The change

```diff
- if hint_timers[bufnr] then
+ local timer_key = ("%d:%s"):format(bufnr, server.name)
+ if hint_timers[timer_key] then
...
- hint_timers[bufnr] = nil
- if vim.api.nvim_buf_is_valid(bufnr) then
-   vim.b[bufnr].perpend_lsp_hint = nil
-   pcall(vim.cmd.redrawstatus)
- end
+ hint_timers[timer_key] = nil
+ ...
+ current[server.name] = nil
```

The state is now keyed by what actually owns it: one timer per (buffer, server), and each callback
removes only its own entry.

## Why this is the standard

- The body states the failure mode precisely enough to reproduce it.
- The fix changes the data model, not the duration.
- It removes a duplicated `cond` in `lualine` in the same pass, because the guard was itself the bug.

## What a weaker version looks like

Bumping `10000` to `20000`, or clearing all hints whenever a new one appears. Both hide the symptom
and leave the ownership bug in place.
