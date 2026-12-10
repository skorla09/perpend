#!/usr/bin/env bash
# Shared helpers for the Perpend harness gates.
# HARNESS_ROOT overrides the repository root; the self-test uses it.

GATES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="${HARNESS_ROOT:-$(cd "$GATES_DIR/../.." && pwd)}"
cd "$REPO_ROOT" 2>/dev/null || {
    echo "ERROR: harness root does not exist: $REPO_ROOT" >&2
    exit 1
}
