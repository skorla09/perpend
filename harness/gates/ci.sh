#!/usr/bin/env bash
# Validate every commit in a range. CI uses this because the staged-file gates
# have no index to inspect after checkout.
# Usage: ci.sh <base-ref>
#   base-ref is the commit before the range (PR base SHA or push "before" SHA).
set -uo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

base="${1:-${HARNESS_BASE:-}}"
if [ -z "$base" ]; then
    echo "WARN: ci.sh needs a base ref; skipping range checks" >&2
    exit 0
fi

# First push of a branch has no previous revision.
case "$base" in
    0000000000000000000000000000000000000000)
        echo "ci: no previous revision; nothing to compare"
        exit 0
        ;;
esac

if ! git rev-parse --verify --quiet "$base^{commit}" >/dev/null; then
    git fetch --no-tags --depth=1 origin "$base" >/dev/null 2>&1 || true
fi
if ! git rev-parse --verify --quiet "$base^{commit}" >/dev/null; then
    echo "WARN: cannot resolve base ref '$base'; skipping range checks" >&2
    exit 0
fi

# The message, change-set, and docs gates did not exist for Perpend's whole
# history. A promotion range that starts before the gates were introduced would
# judge commits that predate the rules. Start at the commit that introduced
# them instead; normal pushes and pull requests already begin after it.
gates_intro="$(git log --format=%H --diff-filter=A -- harness/gates/commit-msg.sh 2>/dev/null | tail -n 1)"
if [ -n "$gates_intro" ] && git merge-base --is-ancestor "$base" "$gates_intro" 2>/dev/null; then
    base="$gates_intro"
fi

commits="$(git rev-list --reverse "$base..HEAD" 2>/dev/null || true)"
if [ -z "$commits" ]; then
    echo "ci: no commits in range"
    exit 0
fi

status=0
msg="$(mktemp "${TMPDIR:-/tmp}/perpend-msg.XXXXXX")"
trap 'rm -f "$msg"' EXIT

for commit in $commits; do
    # A merge commit has no single diff to judge; its parents were checked.
    if [ "$(git rev-list --parents -n 1 "$commit" | wc -w | tr -d '[:space:]')" -gt 2 ]; then
        continue
    fi

    git log -1 --format=%B "$commit" >"$msg"
    files="$(git diff-tree --no-commit-id --name-only -r "$commit")"
    if ! HARNESS_CHANGED_FILES="$files" "$GATES_DIR/commit-msg.sh" "$msg"; then
        echo "ERROR: commit failed the message/spec/docs gates: $commit" >&2
        status=1
    fi
done

exit "$status"
