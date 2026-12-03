#!/usr/bin/env bash
# Validate the structure of an OpenSpec change set.
#   change-lint.sh <dir>...   strict: structural problems block
#   change-lint.sh --all      audit: report every gap, never block
#
# The audit mode exists because change sets written before this harness used
# different headings. New sets are checked strictly at commit time.
set -uo pipefail
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

AUDIT=0
dirs=()
for arg in "$@"; do
    case "$arg" in
        --all) AUDIT=1 ;;
        *) dirs+=("$arg") ;;
    esac
done

if [ "$AUDIT" = 1 ]; then
    dirs=()
    for d in openspec/changes/*/; do
        [ -d "$d" ] && dirs+=("$d")
    done
fi

[ "${#dirs[@]}" -eq 0 ] && exit 0

errors=0
warn() { echo "WARN: $*" >&2; }
problem() {
    if [ "$AUDIT" = 1 ]; then
        echo "WARN: $*" >&2
    else
        echo "ERROR: $*" >&2
        errors=$((errors + 1))
    fi
}

has_heading() {
    local file="$1" pattern="$2"
    grep -Eiq "^##[[:space:]]+($pattern)[[:space:]]*$" "$file"
}

for d in "${dirs[@]}"; do
    if [ ! -d "$d" ]; then
        problem "$d: not a change directory"
        continue
    fi

    name="$(basename "${d%/}")"
    if ! printf '%s' "$name" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$'; then
        warn "$name: change directory name is not kebab-case"
    fi
    [ -f "$d/.openspec.yaml" ] || warn "$name: missing .openspec.yaml"

    # proposal
    p="$d/proposal.md"
    if [ ! -f "$p" ]; then
        problem "$name: proposal.md missing"
    else
        has_heading "$p" 'why|problem' \
            || problem "$name: proposal.md missing 'Why' or 'Problem'"
        has_heading "$p" 'what changes|solution' \
            || problem "$name: proposal.md missing 'What Changes' or 'Solution'"
        has_heading "$p" 'non-goals' \
            || problem "$name: proposal.md missing 'Non-goals'"
        words="$(wc -w <"$p" | tr -d '[:space:]')"
        if [ "${words:-0}" -gt 500 ]; then
            warn "$name: proposal is $words words (limit 500)"
        fi
    fi

    # design
    dfile="$d/design.md"
    if [ ! -f "$dfile" ]; then
        warn "$name: design.md missing"
    else
        has_heading "$dfile" 'alternatives considered|alternatives|decisions' \
            || problem "$name: design.md missing an alternatives section"
        has_heading "$dfile" 'risks|risks / trade-offs' \
            || problem "$name: design.md missing a risks section"
        has_heading "$dfile" 'testing strategy|testing' \
            || problem "$name: design.md missing a testing section"
    fi

    # tasks
    t="$d/tasks.md"
    if [ ! -f "$t" ]; then
        problem "$name: tasks.md missing"
    else
        has_heading "$t" '.*verification|.*testing' \
            || problem "$name: tasks.md missing a verification/testing section"
        has_heading "$t" '.*documentation' \
            || problem "$name: tasks.md missing a documentation section"
        grep -Eq '^[[:space:]]*-[[:space:]]+\[[ xX]\]' "$t" \
            || warn "$name: tasks.md has no checklist items"
    fi
done

if [ "$errors" -gt 0 ]; then
    exit 1
fi
exit 0
