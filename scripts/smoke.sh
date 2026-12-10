#!/usr/bin/env bash
set -euo pipefail

# Perpend startup smoke test.
# Boots the configuration headless and fails if Neovim reports an error.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVIM="${NVIM:-nvim}"

# `-u` does not add the repository to the runtime path or to `package.path`.
# Do both explicitly so the test exercises the working tree rather than an
# installed copy at `stdpath("config")`.
#
# The same boot asserts dashboard state: snacks.nvim must load with the
# dashboard enabled and register both notifier keymaps, so a regression in the
# dashboard replacement fails here instead of going unnoticed.
#
# It also asserts the smear cursor keeps particles disabled: re-enabling them
# is a visual regression that startup would otherwise not catch.
#
# It also asserts the configured shell is executable. A hardcoded or stale
# `&shell` would make :! and :terminal fail only when the user tries them.
OUTPUT="$(
    PERPEND_ROOT="$REPO_ROOT" "$NVIM" --headless \
        --cmd "lua local root = vim.env.PERPEND_ROOT; vim.opt.rtp:prepend(root); package.path = root .. '/lua/?.lua;' .. root .. '/lua/?/init.lua;' .. package.path" \
        -u "$REPO_ROOT/init.lua" \
        "+lua local ok, snacks = pcall(require, 'snacks'); assert(ok, 'snacks.nvim failed to load'); assert(snacks.config.dashboard.enabled, 'snacks dashboard is not enabled'); assert(vim.fn.maparg('<leader>nd', 'n') ~= '', 'notifier keymap <leader>nd is missing'); assert(vim.fn.maparg('<leader>nh', 'n') ~= '', 'notifier keymap <leader>nh is missing')" \
        "+lua assert(require('smear_cursor.config').particles_enabled == false, 'smear cursor particles are enabled')" \
        "+lua local shell = vim.fn.split(vim.o.shell)[1] or ''; assert(shell ~= '' and vim.fn.executable(shell) == 1, 'configured shell is not executable: ' .. vim.o.shell)" \
        "+lua local version = require('config.version').get(); assert(version:match('^%d+%.%d+%.%d+'), 'VERSION is missing or invalid: ' .. version); assert(vim.fn.exists(':PerpendVersion') == 2, 'PerpendVersion command is missing')" \
        +qa 2>&1
)" || {
    echo "Perpend smoke test FAILED" >&2
    echo "$OUTPUT" >&2
    exit 1
}

# `grep -E` keeps the alternation portable across GNU and BSD grep.
if grep -Eqi 'error|traceback' <<<"$OUTPUT"; then
    echo "Perpend smoke test FAILED — errors found in output" >&2
    echo "$OUTPUT" >&2
    exit 1
fi

echo "Perpend smoke test passed"
