#!/usr/bin/env bash
# Check Lua formatting. Staged files by default, all tracked files with --all.
set -uo pipefail
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

if ! command -v stylua >/dev/null 2>&1; then
    echo "WARN: stylua not found; skipping format check" >&2
    exit 0
fi

files=()
list=""
if [ "${1:-}" = "--all" ]; then
    list="$(git ls-files '*.lua' 2>/dev/null || true)"
else
    list="$(git diff --cached --name-only --diff-filter=ACM -- '*.lua' 2>/dev/null || true)"
fi
while IFS= read -r f; do
    [ -n "$f" ] && [ -f "$f" ] && files+=("$f")
done <<<"$list"

[ "${#files[@]}" -eq 0 ] && exit 0

if ! stylua --check "${files[@]}"; then
    echo "ERROR: stylua --check failed. Run: stylua ${files[*]}" >&2
    exit 1
fi
exit 0
