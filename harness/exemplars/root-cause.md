# Exemplar: fix the cause, not the symptom

Commit: `b0627cd` — `fix: respect the user's shell instead of forcing bash`

## Context

`:!` and `:terminal` failed on systems without `/bin/bash`, and silently ignored the user's chosen
shell. The tempting fix is to detect the platform and pick another absolute path. The actual cause was
that the configuration overwrote `&shell` at all.

## The change

```diff
--- a/init.lua
+++ b/init.lua
@@ -1,2 +1 @@
 require("config.lazy")
-vim.opt.shell = "/bin/bash"
```

One deleted line. Neovim's default (`$SHELL`, or `sh` when unset) was already correct.

## Why this is the standard

- The body names the previous failure mode: portability across Linux, macOS, and WSL.
- It deletes the cause instead of adding a platform branch.
- It leaves the user's configuration in control, which is the correct responsibility boundary.

## What a weaker version looks like

```lua
if vim.fn.has("mac") == 1 then
  vim.opt.shell = "/bin/zsh"
else
  vim.opt.shell = "/bin/bash"
end
```

That fixes the reported machine and breaks the next one. The follow-up (`d2a9d4c`) added a smoke
assertion so a stale or hardcoded shell fails the test instead of failing at `:!`.
