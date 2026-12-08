#!/usr/bin/env bash
set -Eeuo pipefail

# Validates the shape of docs/journal entries. It does not judge whether a
# finding is correct; that is the reviewer's job.
#
# A journal file is one pull request. Each finding is a `##` section inside
# that file. Every section must carry the same required fields.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JOURNAL_DIR="$REPO_ROOT/docs/journal"
FAILED=0

if [[ ! -d "$JOURNAL_DIR" ]]; then
    exit 0
fi

# The literal values from TEMPLATE.md. An entry that still contains one of
# these is a copied template, not a record.
# shellcheck disable=SC2016  # backticks and <...> are literal markdown
PLACEHOLDERS=(
    '#<number> (or `none`)'
    'proposed | applied | rejected'
    'low | medium | high'
    '<sha> (required when applied)'
    '<AGENTS.md section or ADR>'
    '<what is wrong and why it matters>'
    '<the smallest correct change>'
    '`<path>:<line>` (`<function or section>`)'
    '<command or check>'
)

fail() {
    printf 'Error: %s\n' "$*" >&2
    FAILED=1
}

field_value() {
    local file="$1"
    local label="$2"

    sed -nE "s/^- \\*\\*${label}:\\*\\* (.*)$/\\1/p" "$file" | head -n 1
}

required_field() {
    local file="$1"
    local name="$2"
    local label="$3"
    local value
    local placeholder

    value="$(field_value "$file" "$label")"
    if [[ -z "$value" ]]; then
        fail "$name: missing or empty '$label' field"
        return
    fi

    for placeholder in "${PLACEHOLDERS[@]}"; do
        if [[ "$value" == "$placeholder" ]]; then
            fail "$name: '$label' still contains the template placeholder"
            return
        fi
    done
}

validate_entry() {
    local entry="$1"
    local name="$2"
    local status
    local severity

    for field in PR Status Severity Rule Finding Fix Where Verified; do
        required_field "$entry" "$name" "$field"
    done

    status="$(field_value "$entry" Status)"
    case "$status" in
        proposed|applied|rejected) ;;
        *) fail "$name: Status must be proposed, applied, or rejected (found '${status:-none}')" ;;
    esac

    severity="$(field_value "$entry" Severity)"
    case "$severity" in
        low|medium|high) ;;
        *) fail "$name: Severity must be low, medium, or high (found '${severity:-none}')" ;;
    esac

    if [[ "$status" == "applied" ]] && ! grep -qE '^[0-9a-f]{7,40}$' <<< "$(field_value "$entry" Commit)"; then
        fail "$name: applied entries need a Commit field with a git SHA"
    fi

    # The backticks are literal markdown, not command substitution.
    # shellcheck disable=SC2016
    if ! grep -qE '^- \*\*Where:\*\* `[^`]+:[0-9]+` \(`?[^`)]+`?\)' "$entry"; then
        fail "$name: Where must look like \`path:line\` (\`symbol\`)"
    fi
}

for file in "$JOURNAL_DIR"/*.md; do
    [[ -e "$file" ]] || continue

    name="$(basename "$file")"
    case "$name" in
        README.md|TEMPLATE.md)
            continue
            ;;
    esac

    if [[ ! "$name" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9-]+\.md$ ]]; then
        fail "$name: expected YYYY-MM-DD-<slug>.md"
    fi

    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT

    if ! awk -v dir="$tmpdir" '
        /^## / {
            if (out != "") close(out)
            n++
            out = dir "/entry-" n ".md"
        }
        n > 0 { print > out }
        END { exit (n > 0) ? 0 : 2 }
    ' "$file"; then
        fail "$name: no entries; each finding needs a '## <title>' section"
        rm -rf "$tmpdir"
        continue
    fi

    for entry in "$tmpdir"/entry-*.md; do
        [[ -e "$entry" ]] || continue
        validate_entry "$entry" "$name"
    done

    rm -rf "$tmpdir"
done

if [[ "$FAILED" == "0" ]]; then
    echo "Journal checks passed"
fi

exit "$FAILED"
