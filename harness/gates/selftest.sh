#!/usr/bin/env bash
# Prove each gate blocks what it should, then passes a clean change.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
G="$ROOT/harness/gates"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/perpend-gates.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

cd "$TMP" || exit 1
export HARNESS_ROOT="$TMP" MODE=block SKIP_SMOKE=1

pass=0
fail=0
expect_fail() {
    local label="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        echo "FAIL (expected block): $label"
        fail=$((fail + 1))
    else
        echo "ok (blocked): $label"
        pass=$((pass + 1))
    fi
}
expect_ok() {
    local label="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        echo "ok (passed): $label"
        pass=$((pass + 1))
    else
        echo "FAIL (expected pass): $label"
        fail=$((fail + 1))
    fi
}

git init -q -b main
git config user.email test@example.com
git config user.name test
mkdir -p lua lsp scripts openspec/changes
printf 'indent_type = "Spaces"\nindent_width = 2\n' >stylua.toml
printf '#!/usr/bin/env bash\nexit 0\n' >scripts/smoke.sh
printf 'docs\n' >README.md
git add -A
git commit -qm "chore: init"

# 1. branch
expect_fail "commit on main" "$G/core/branch.sh"
git switch -q -c work
expect_ok "commit on feature branch" "$G/core/branch.sh"

# 2. spec present
printf 'return {}\n' >lua/x.lua
git add lua/x.lua
printf 'feat: add thing\n\nWhy.\n' >msg
expect_fail "behavior change without change set" "$G/core/spec-present.sh" msg
printf 'feat: add thing\n\nWhy.\n\nChange: none — test fixture\n' >msg
expect_ok "explicit change opt-out" "$G/core/spec-present.sh" msg

# 3. docs coupled
printf 'feat: add thing\n\nWhy.\n' >msg
expect_fail "behavior change without docs" "$G/core/docs-coupled.sh" msg
printf 'feat: add thing\n\nWhy.\n\nDocs: none — test fixture\n' >msg
expect_ok "explicit docs opt-out" "$G/core/docs-coupled.sh" msg

# 4. change-lint
git reset -q
mkdir -p openspec/changes/demo
cat >openspec/changes/demo/proposal.md <<'EOF'
# Proposal: Demo

## Why

Because.

## What Changes

Something.
EOF
cat >openspec/changes/demo/design.md <<'EOF'
# Design: Demo

## Alternatives Considered

None.

## Risks

Low.

## Testing Strategy

Run the gate.
EOF
cat >openspec/changes/demo/tasks.md <<'EOF'
# Tasks: Demo

## 1. Verification

- [ ] 1.1 Run it.

## 2. Documentation

- [ ] 2.1 Document it.
EOF
expect_fail "proposal without Non-goals" "$G/core/change-lint.sh" openspec/changes/demo
printf '\n## Non-goals\n\nNothing.\n' >>openspec/changes/demo/proposal.md
expect_ok "structurally complete change set" "$G/core/change-lint.sh" openspec/changes/demo

# 5. commit message
printf 'updated stuff\n' >msg
expect_fail "non-conventional subject" "$G/commit-msg.sh" msg
printf 'feat(lsp): add a server\n\nExplain the previous failure and why. ADR-008.\n' >msg
expect_ok "conventional commit" "$G/commit-msg.sh" msg

# A message that git will reduce to an empty body must not satisfy the body rule.
printf 'feat: add a thing\n\n# this is a comment, not a body\n' >msg
expect_fail "feat body is only a comment" "$G/commit-msg.sh" msg

# 6. formatting
git reset -q
printf 'local function f()\n    return 1\nend\n' >lua/bad.lua
git add lua/bad.lua
if command -v stylua >/dev/null 2>&1; then
    expect_fail "stylua violation" "$G/lua/stylua.sh"
else
    echo "skip (stylua not installed): stylua violation"
fi

# 7. clean change
git reset -q
stylua lua/x.lua >/dev/null 2>&1 || true
printf 'readme\n' >>README.md
git add lua/x.lua README.md openspec/changes/demo
expect_ok "clean staged change (pre-commit)" "$G/pre-commit.sh" --staged
printf 'feat: add a thing\n\nExplain the previous failure and why. ADR-008.\n' >msg
expect_ok "clean staged change (commit-msg)" "$G/commit-msg.sh" msg

# 8. commit-range checks (CI)
git commit -q -F msg
expect_ok "ci range passes a clean commit" "$G/ci.sh" main

git switch -q -c ci-bad main
printf 'return {}\n' >lua/y.lua
git add lua/y.lua
git commit -qm "feat: add y"
expect_fail "ci range blocks a commit without body/docs/change set" "$G/ci.sh" main

# 9. a promotion range that starts before the gates existed
git switch -q -c legacy main
git commit -q --allow-empty -m "docs: a legacy subject written before the commit gate existed and far too long"
mkdir -p harness/gates
printf '#!/usr/bin/env bash\nexit 0\n' >harness/gates/commit-msg.sh
git add harness/gates/commit-msg.sh
git commit -qm "feat(harness): introduce the commit message gate

The range check needs a starting point. ADR-008."
git commit -q --allow-empty -m "fix(ci): start the range at the gate

A promotion must not judge commits that predate the rules. ADR-008."
expect_ok "ci range starts at the gate introduction" "$G/ci.sh" main
git commit -q --allow-empty -m "docs: another subject written after the gate that is also far too long to pass"
expect_fail "ci range still blocks a bad commit after the gate" "$G/ci.sh" main

echo
echo "selftest: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
