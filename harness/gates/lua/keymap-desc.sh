#!/usr/bin/env bash
# Every literal vim.keymap.set call should carry a desc. Warning only until
# proven quiet.
#
# Calls that forward an `opts` variable (a local wrapper) are skipped: the desc
# lives at the call sites, which this check also reads.
set -uo pipefail
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

list=""
if [ "${1:-}" = "--all" ]; then
    list="$(git ls-files 'lua/keymaps/*.lua' 2>/dev/null || true)"
else
    list="$(git diff --cached --name-only --diff-filter=ACM -- 'lua/keymaps/*.lua' 2>/dev/null || true)"
fi

files=()
while IFS= read -r f; do
    [ -n "$f" ] && [ -f "$f" ] && files+=("$f")
done <<<"$list"

[ "${#files[@]}" -eq 0 ] && exit 0

# Track parentheses across lines so a multi-line call is judged as one unit.
# Warn only when the call passes a literal options table and has no `desc`.
for f in "${files[@]}"; do
    awk '
        function scan(s,   i, c, n) {
            n = length(s)
            for (i = 1; i <= n; i++) {
                c = substr(s, i, 1)
                if (c == "(") depth++
                else if (c == ")") depth--
            }
            if (s ~ /desc[[:space:]]*=/) has_desc = 1
            if (s ~ /\{/) has_table = 1
        }
        {
            if (!in_call) {
                p = index($0, "vim.keymap.set(")
                if (p == 0) next
                in_call = 1
                start = FNR
                depth = 0
                has_desc = 0
                has_table = 0
                scan(substr($0, p))
            } else {
                scan($0)
            }
            if (in_call && depth <= 0) {
                if (!has_desc && has_table) print FILENAME ":" start
                in_call = 0
            }
        }
    ' "$f"
done | while IFS= read -r hit; do
    echo "WARN: vim.keymap.set without desc: $hit" >&2
done

exit 0
