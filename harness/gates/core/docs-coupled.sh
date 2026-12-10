#!/usr/bin/env bash
# A behavior change must move the documents that describe it, or opt out.
# Usage: docs-coupled.sh <commit-message-file>
set -uo pipefail
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

MODE="${MODE:-warn}"
msg_file="${1:-}"

# CI checks a commit range; locally we check the index.
if [ -n "${HARNESS_CHANGED_FILES:-}" ]; then
    staged="$HARNESS_CHANGED_FILES"
else
    staged="$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null || true)"
fi
behavior="$(printf '%s\n' "$staged" | grep -E '^(lua/|lsp/|init\.lua$|install\.sh$|update\.sh$|lazy-lock\.json$)' || true)"
docs="$(printf '%s\n' "$staged" | grep -E '^(README\.md$|AGENTS\.md$|CHANGELOG\.md$|VERSION$|docs/)' || true)"

[ -z "$behavior" ] && exit 0
[ -n "$docs" ] && exit 0

if [ -n "$msg_file" ] && [ -f "$msg_file" ] \
    && grep -Eiq '^Docs:[[:space:]]+none[[:space:]]*(—|-|--)[[:space:]]*[^[:space:]]' "$msg_file"; then
    exit 0
fi

message="behavior files staged with no documentation change: see 'Docs: none — <reason>'"
if [ "$MODE" = "block" ]; then
    echo "ERROR: $message" >&2
    exit 1
fi
echo "WARN: $message" >&2
exit 0
