#!/usr/bin/env bash
# Refuse commits on main. main is release-only (ADR-007).
set -uo pipefail
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

MODE="${MODE:-block}"
branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null || true)"

if [ "$branch" = "main" ]; then
    if [ "$MODE" = "warn" ]; then
        echo "WARN: main is release-only (ADR-007); commit on a feature branch" >&2
        exit 0
    fi
    echo "ERROR: refusing to commit on main — main is release-only (ADR-007)." >&2
    echo "       Create a feature/fix/docs branch from dev instead." >&2
    exit 1
fi

exit 0
