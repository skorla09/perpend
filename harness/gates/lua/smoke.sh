#!/usr/bin/env bash
# Boot the configuration headless. Set SKIP_SMOKE=1 to skip.
set -uo pipefail
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

if [ "${SKIP_SMOKE:-0}" = "1" ]; then
    exit 0
fi
if ! command -v nvim >/dev/null 2>&1; then
    echo "WARN: nvim not found; skipping smoke test" >&2
    exit 0
fi
if [ ! -f scripts/smoke.sh ]; then
    echo "WARN: scripts/smoke.sh missing; skipping smoke test" >&2
    exit 0
fi

if ! bash scripts/smoke.sh; then
    echo "ERROR: smoke test failed" >&2
    exit 1
fi
exit 0
