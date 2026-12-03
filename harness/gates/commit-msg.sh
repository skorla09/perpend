#!/usr/bin/env bash
# Validate the commit message and the change/context coupling.
# Usage: commit-msg.sh <message-file>
set -uo pipefail
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

msg_file="${1:-}"
if [ -z "$msg_file" ] || [ ! -f "$msg_file" ]; then
    echo "ERROR: commit-msg.sh needs a message file" >&2
    exit 1
fi

subject="$(head -n 1 "$msg_file")"

# Merge and revert commits are generated; do not police their format.
case "$subject" in
    Merge\ * | Revert\ *) exit 0 ;;
esac

status=0
body="$(tail -n +2 "$msg_file" | sed '/^[[:space:]]*$/d' || true)"

if ! printf '%s' "$subject" | grep -Eq '^(feat|fix|docs|style|refactor|perf|test|chore|build|ci|release)(\([a-z0-9._-]+\))?: .+'; then
    echo "ERROR: subject must be 'type(scope): imperative summary' — got: $subject" >&2
    status=1
fi

if [ "${#subject}" -gt 72 ]; then
    echo "ERROR: subject is ${#subject} chars (max 72)" >&2
    status=1
fi

if printf '%s' "$subject" | grep -Eq '^(feat|fix)(\(|:)'; then
    if [ -z "$body" ]; then
        echo "ERROR: feat/fix commits need a body: the failure mode and why" >&2
        status=1
    fi
fi

if [ -n "$body" ]; then
    if ! printf '%s' "$body" | grep -Eq 'N-[0-9]{3}|ADR-[0-9]{3}|https?://|Refs:[[:space:]]+none'; then
        echo "WARN: body has no N-/ADR/URL reference or 'Refs: none — <reason>'" >&2
    fi
fi

MODE="${MODE:-warn}" "$GATES_DIR/core/spec-present.sh" "$msg_file" || status=1
MODE="${MODE:-warn}" "$GATES_DIR/core/docs-coupled.sh" "$msg_file" || status=1

exit "$status"
