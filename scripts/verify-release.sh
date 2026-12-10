#!/usr/bin/env bash
set -Eeuo pipefail

# Perpend release verification.
#
# Confirms that VERSION, CHANGELOG.md, lazy-lock.json, and — unless --pre-tag
# or --consistency is given — the git tag all describe the same release. It
# automates the checks; it never commits, tags, or pushes.
#
# See docs/handbook/release-process.md.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVIM="${NVIM:-nvim}"
PRE_TAG=0
CONSISTENCY=0
VERSION_VALUE=""

say() {
    printf '%s\n' "$*"
}

warn() {
    printf 'Warning: %s\n' "$*" >&2
}

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

usage() {
    cat <<'EOF'
Perpend release verification

Usage:
  bash scripts/verify-release.sh [--pre-tag | --consistency]

Options:
  --pre-tag       Check VERSION, CHANGELOG.md, and lazy-lock.json only. Use
                  before creating the tag, while the tree still has
                  uncommitted changes.
  --consistency   Check that the files agree with each other without requiring
                  a release version. This is the mode CI runs on every push.
  --help          Show this help

Without --pre-tag or --consistency, the tag v$(cat VERSION) must exist, be
annotated, point at HEAD, and contain the same VERSION. The working tree must
be clean.

Environment:
  NVIM        Neovim binary used to validate lazy-lock.json (default: nvim)
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --pre-tag)
                PRE_TAG=1
                shift
                ;;
            --consistency)
                CONSISTENCY=1
                shift
                ;;
            --help|-h)
                usage
                exit 0
                ;;
            *)
                usage >&2
                exit 1
                ;;
        esac
    done

    if [[ "$PRE_TAG" == "1" && "$CONSISTENCY" == "1" ]]; then
        die "--pre-tag and --consistency are mutually exclusive"
    fi
}

check_version() {
    local file="$REPO_ROOT/VERSION"
    local lines

    [[ -f "$file" ]] || die "VERSION is missing"

    lines="$(grep -c . "$file" || true)"
    [[ "$lines" == "1" ]] || die "VERSION must contain exactly one non-empty line (found $lines)"

    VERSION_VALUE="$(head -n 1 "$file" | tr -d '[:space:]')"
    [[ -n "$VERSION_VALUE" ]] || die "VERSION is empty"

    local base="$VERSION_VALUE"
    if [[ "$base" == *-dev ]]; then
        base="${base%-dev}"
    fi

    if [[ ! "$base" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
        die "VERSION is not MAJOR.MINOR.PATCH without leading zeros: $VERSION_VALUE"
    fi

    if [[ "$VERSION_VALUE" == *-dev && "$CONSISTENCY" == "0" ]]; then
        die "VERSION is a development version ($VERSION_VALUE); strip the -dev suffix before releasing"
    fi
}

check_changelog_heading() {
    [[ -f "$REPO_ROOT/CHANGELOG.md" ]] || die "CHANGELOG.md is missing"

    grep -qE '^## \[Unreleased\]' "$REPO_ROOT/CHANGELOG.md" \
        || die "CHANGELOG.md has no '## [Unreleased]' heading"
}

check_changelog_release() {
    local changelog="$REPO_ROOT/CHANGELOG.md"
    local version_re="${VERSION_VALUE//./\\.}"
    local entries

    # The Unreleased section must be empty at release time: no prose, no
    # bullets, no group headings between it and the next version heading.
    if ! awk '
        /^## \[Unreleased\]/ { in_unreleased = 1; next }
        in_unreleased && /^## \[/ { in_unreleased = 0 }
        in_unreleased && NF { found = 1 }
        END { exit found ? 1 : 0 }
    ' "$changelog"; then
        die "CHANGELOG.md still has entries under [Unreleased]; move them into the release heading"
    fi

    entries="$(grep -cE "^## \[$version_re\] - [0-9]{4}-[0-9]{2}-[0-9]{2}$" "$changelog" || true)"
    [[ "$entries" == "1" ]] \
        || die "CHANGELOG.md needs exactly one '## [$VERSION_VALUE] - YYYY-MM-DD' entry (found $entries)"
}

check_lockfile() {
    local lock="$REPO_ROOT/lazy-lock.json"

    [[ -f "$lock" ]] || die "lazy-lock.json is missing"

    if ! command -v "$NVIM" >/dev/null 2>&1; then
        warn "Neovim not found ($NVIM); skipping lazy-lock.json validation"
        return
    fi

    # Validate the JSON and require a pinned 40-character commit per plugin.
    # A hand-edited or badly merged lockfile otherwise fails much later, when
    # lazy.nvim tries to restore it.
    PERPEND_LOCK="$lock" "$NVIM" --headless --clean --cmd "lua local f=assert(io.open(vim.env.PERPEND_LOCK,'r')); local t=f:read('*a'); f:close(); local ok,d=pcall(vim.json.decode,t); if not ok then io.stderr:write('lazy-lock.json is not valid JSON\n'); os.exit(1) end; local n,u=0,{}; for k,v in pairs(d) do n=n+1; local c=type(v)=='table' and v.commit or nil; if type(c)~='string' or #c~=40 or not c:match('^%x+$') then u[#u+1]=k end end; table.sort(u); if n==0 then io.stderr:write('lazy-lock.json has no plugin entries\n'); os.exit(1) end; if #u>0 then io.stderr:write('lazy-lock.json entries without a pinned 40-character commit: '..table.concat(u,', ')..'\n'); os.exit(1) end" +qa \
        || die "lazy-lock.json failed validation"
}

check_tag() {
    local tag="v$VERSION_VALUE"
    local head_commit tag_commit tag_version

    git -C "$REPO_ROOT" rev-parse -q --verify "refs/tags/$tag" >/dev/null \
        || die "tag $tag does not exist; create it with: git tag -a $tag -m \"Perpend $VERSION_VALUE\""

    [[ "$(git -C "$REPO_ROOT" cat-file -t "refs/tags/$tag")" == "tag" ]] \
        || die "tag $tag is lightweight; ADR-006 requires an annotated tag"

    head_commit="$(git -C "$REPO_ROOT" rev-parse HEAD)"
    tag_commit="$(git -C "$REPO_ROOT" rev-parse "refs/tags/$tag^{commit}")"
    [[ "$head_commit" == "$tag_commit" ]] \
        || die "tag $tag points at $tag_commit, not HEAD ($head_commit)"

    [[ -z "$(git -C "$REPO_ROOT" status --porcelain)" ]] \
        || die "the working tree is dirty; commit or stash before publishing the tag"

    tag_version="$(git -C "$REPO_ROOT" show "refs/tags/$tag:VERSION" | head -n 1 | tr -d '[:space:]')"
    [[ "$tag_version" == "$VERSION_VALUE" ]] \
        || die "tag $tag contains VERSION '$tag_version', expected '$VERSION_VALUE'"
}

parse_args "$@"

check_version
check_changelog_heading
check_lockfile

if [[ "$CONSISTENCY" == "1" ]]; then
    say "Consistency checks passed for $VERSION_VALUE."
    exit 0
fi

check_changelog_release

if [[ "$PRE_TAG" == "1" ]]; then
    say "Pre-tag checks passed for $VERSION_VALUE."
    exit 0
fi

check_tag

say "Release v$VERSION_VALUE verified: VERSION, CHANGELOG.md, lazy-lock.json, and tag agree."
