#!/usr/bin/env bash
set -Eeuo pipefail

# Mechanical checks for the rules in AGENTS.md and the ADRs.
# Anything that needs judgement belongs in review, not here.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGETS=("$REPO_ROOT/init.lua" "$REPO_ROOT/lua" "$REPO_ROOT/lsp")
FAILED=0

fail() {
    printf 'Error: %s\n' "$*" >&2
    FAILED=1
}

check_absent() {
    local pattern="$1"
    local reason="$2"
    local found

    found="$(grep -rnE -- "$pattern" "${TARGETS[@]}" 2>/dev/null || true)"
    if [[ -n "$found" ]]; then
        fail "$reason"
        printf '%s\n' "$found" >&2
    fi
}

check_absent "mason\\.nvim|mason-lspconfig|require\\([\"']mason" \
    "Mason is not allowed; LSP servers live on \$PATH (ADR-004)"
check_absent "require\\([\"']lspconfig[\"']\\)" \
    "Use vim.lsp.enable()/vim.lsp.config(), not require('lspconfig') (ADR-004)"
check_absent "nvim_(buf_)?set_keymap" \
    "Use vim.keymap.set so every mapping can carry a desc (ADR-001)"
check_absent "vim\\.o\\.shell[[:space:]]*=[[:space:]]*[\"']/" \
    "Do not hardcode an absolute shell path (AGENTS.md)"

if ! git -C "$REPO_ROOT" ls-files --error-unmatch lazy-lock.json >/dev/null 2>&1; then
    fail "lazy-lock.json must be committed (ADR-005)"
fi

if [[ "$FAILED" == "0" ]]; then
    echo "Convention checks passed"
fi

exit "$FAILED"
