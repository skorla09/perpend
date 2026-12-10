#!/usr/bin/env bash
# Run the harness gates.
#   pre-commit.sh --staged   branch, staged format, staged change sets, smoke
#   pre-commit.sh --all      audit everything; no branch or message checks
set -uo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

export MODE="${MODE:-block}"
mode="${1:---staged}"
status=0

run() { "$@" || status=1; }

if [ "$mode" = "--all" ]; then
    run "$GATES_DIR/core/change-lint.sh" --all
    run "$GATES_DIR/lua/stylua.sh" --all
    run "$GATES_DIR/lua/keymap-desc.sh" --all
    run "$GATES_DIR/lua/smoke.sh"
else
    run "$GATES_DIR/core/branch.sh"

    change_dirs=()
    while IFS= read -r d; do
        [ -n "$d" ] && change_dirs+=("$d")
    done < <(git diff --cached --name-only --diff-filter=ACM 2>/dev/null \
        | sed -n 's#^\(openspec/changes/[^/]*/\).*#\1#p' | sort -u)
    if [ "${#change_dirs[@]}" -gt 0 ]; then
        run "$GATES_DIR/core/change-lint.sh" "${change_dirs[@]}"
    fi

    run "$GATES_DIR/lua/stylua.sh"
    run "$GATES_DIR/lua/keymap-desc.sh"
    run "$GATES_DIR/lua/smoke.sh"
fi

if [ "$status" -ne 0 ]; then
    echo "harness: gates failed" >&2
fi
exit "$status"
