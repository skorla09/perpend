#!/usr/bin/env bash
set -Eeuo pipefail

# Perpend installation script.
# Installs only the runtime configuration files to the Neovim config directory.
# For contributing, clone the full repository instead.

REPO_URL="${REPO_URL:-https://github.com/skorla09/perpend.git}"
REPO_REF="${REPO_REF:-main}"
APP_NAME="${NVIM_APPNAME:-nvim}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
NVIM_DIR="${NVIM_DIR:-$CONFIG_HOME/$APP_NAME}"
DATA_DIR="$DATA_HOME/$APP_NAME"
SOURCE_DIR="${SOURCE_DIR:-}"
TEMP_DIR=""
DRY_RUN=0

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

cleanup() {
    if [[ -n "$TEMP_DIR" && -d "$TEMP_DIR" ]]; then
        rm -rf "$TEMP_DIR"
    fi
}

usage() {
    cat <<'EOF'
Perpend installer

Usage:
  bash install.sh [options]

Options:
  --source DIR       Install from a local Perpend checkout instead of cloning
  --dry-run          Show what would be installed, without changing the install directory
  --help             Show this help

Environment:
  NVIM_APPNAME       Neovim app name (default: nvim)
  NVIM_DIR           Install directory (default: $XDG_CONFIG_HOME/nvim)
  REPO_URL           Git repository to clone
  REPO_REF           Git branch or tag to install (default: main)
  SOURCE_DIR         Same as --source
  SKIP_BACKUP=1      Remove an existing config without backing it up
  SKIP_NVIM_CHECK=1  Skip the Neovim presence and version check

Perpend supports Linux, macOS, and WSL. Native Windows is not supported by
this bash installer.
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --source)
                [[ $# -ge 2 ]] || die "--source requires a directory"
                SOURCE_DIR="$2"
                shift 2
                ;;
            --source=*)
                SOURCE_DIR="${1#*=}"
                shift
                ;;
            --dry-run)
                DRY_RUN=1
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
}

check_optional_command() {
    if ! command -v "$1" >/dev/null 2>&1; then
        warn "optional dependency not found: $1"
    fi
}

check_neovim() {
    if [[ "${SKIP_NVIM_CHECK:-0}" == "1" ]]; then
        warn "skipping Neovim check (SKIP_NVIM_CHECK=1)"
        return
    fi

    if ! command -v nvim >/dev/null 2>&1; then
        die "Neovim 0.12+ is required but 'nvim' was not found on PATH"
    fi

    local version
    version="$(nvim --version | head -n 1 | awk '{print $2}')"
    version="${version#v}"

    if [[ ! "$version" =~ ^([0-9]+)\.([0-9]+) ]]; then
        die "could not parse the Neovim version: $version"
    fi

    local major="${BASH_REMATCH[1]}"
    local minor="${BASH_REMATCH[2]}"

    if (( major < 0 || (major == 0 && minor < 12) )); then
        die "Neovim 0.12+ is required; found $version"
    fi
}

check_git() {
    if ! command -v git >/dev/null 2>&1; then
        die "git is required"
    fi

    local version
    version="$(git --version | awk '{print $3}')"
    if [[ "$version" =~ ^([0-9]+)\.([0-9]+) ]]; then
        local major="${BASH_REMATCH[1]}"
        local minor="${BASH_REMATCH[2]}"
        if (( major < 2 || (major == 2 && minor < 19) )); then
            warn "git $version is older than 2.19; lazy.nvim partial clones may not work"
        fi
    fi
}

check_platform() {
    local os
    os="$(uname -s)"
    case "$os" in
        Linux|Darwin)
            ;;
        *)
            warn "unsupported platform: $os; Perpend supports Linux, macOS, and WSL"
            ;;
    esac
}

is_wsl() {
    if [[ -n "${WSL_DISTRO_NAME:-}" ]]; then
        return 0
    fi
    if [[ -r /proc/version ]] && grep -qi microsoft /proc/version; then
        return 0
    fi
    return 1
}

check_optional_dependencies() {
    local command_name

    for command_name in rg fd node npm; do
        check_optional_command "$command_name"
    done

    if ! command -v tar >/dev/null 2>&1; then
        warn "tar not found; Treesitter parsers will not install"
    fi

    if ! command -v curl >/dev/null 2>&1; then
        warn "curl not found; Treesitter parsers will not install"
    fi

    if ! command -v tree-sitter >/dev/null 2>&1; then
        warn "tree-sitter-cli 0.26.1+ not found; Treesitter parsers will not build"
    fi

    if ! command -v cc >/dev/null 2>&1 \
        && ! command -v gcc >/dev/null 2>&1 \
        && ! command -v clang >/dev/null 2>&1; then
        warn "no C compiler found (cc, gcc, or clang); Treesitter parsers may fail to build"
    fi

    for command_name in \
        lua-language-server \
        bash-language-server \
        vtsls \
        vscode-html-language-server \
        vscode-css-language-server; do
        check_optional_command "$command_name"
    done

    for command_name in stylua prettierd prettier eslint_d shellcheck; do
        check_optional_command "$command_name"
    done

    if [[ "$(uname -s)" == "Darwin" ]]; then
        check_optional_command pbcopy
    elif is_wsl; then
        if ! command -v clip.exe >/dev/null 2>&1 \
            && ! command -v powershell.exe >/dev/null 2>&1; then
            warn "no WSL clipboard command found (clip.exe or powershell.exe)"
        fi
    elif ! command -v wl-copy >/dev/null 2>&1 \
        && ! command -v xclip >/dev/null 2>&1 \
        && ! command -v xsel >/dev/null 2>&1; then
        warn "no clipboard provider found (wl-copy, xclip, or xsel)"
    fi
}

resolve_source() {
    if [[ -n "$SOURCE_DIR" ]]; then
        [[ -d "$SOURCE_DIR" ]] || die "source directory does not exist: $SOURCE_DIR"
        SOURCE_DIR="$(cd "$SOURCE_DIR" && pwd)"
        say "Using local checkout: $SOURCE_DIR"
        return
    fi

    check_git

    say "Cloning Perpend ($REPO_REF)..."
    TEMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/perpend.XXXXXX")"
    if ! git clone --depth 1 --branch "$REPO_REF" "$REPO_URL" "$TEMP_DIR/perpend"; then
        die "failed to clone $REPO_URL ($REPO_REF)"
    fi
    SOURCE_DIR="$TEMP_DIR/perpend"
}

validate_source() {
    local file

    for file in init.lua lua lsp VERSION; do
        if [[ ! -e "$SOURCE_DIR/$file" ]]; then
            die "source is missing expected file: $file"
        fi
    done
}

next_backup_path() {
    local path
    path="${NVIM_DIR}.bak.$(date +%Y%m%d-%H%M%S)"
    while [[ -e "$path" || -L "$path" ]]; do
        path="${path}.1"
    done
    printf '%s\n' "$path"
}

report_plan() {
    say "Dry run: the install directory will not be changed."
    say ""
    say "Version:   $(head -n 1 "$SOURCE_DIR/VERSION")"
    say "Target:    $NVIM_DIR"
    say ""

    if [[ -e "$NVIM_DIR" || -L "$NVIM_DIR" ]]; then
        if [[ "${SKIP_BACKUP:-0}" == "1" ]]; then
            say "Existing config would be removed (SKIP_BACKUP=1)."
        else
            say "Existing config would be backed up to: $(next_backup_path)"
        fi
    else
        say "No existing config; a fresh install would be created."
    fi

    say ""
    say "Would install: init.lua lua/ lsp/ VERSION lazy-lock.json"
}

install_config() {
    if [[ -e "$NVIM_DIR" || -L "$NVIM_DIR" ]]; then
        if [[ "${SKIP_BACKUP:-0}" == "1" ]]; then
            say "Removing existing config (SKIP_BACKUP=1): $NVIM_DIR"
            rm -rf "$NVIM_DIR"
        else
            local backup
            backup="$(next_backup_path)"
            say "Backing up existing config to: $backup"
            mv "$NVIM_DIR" "$backup"
        fi
    fi

    say "Installing to $NVIM_DIR..."
    mkdir -p "$NVIM_DIR"
    mkdir -p "$DATA_DIR/undo"

    cp "$SOURCE_DIR/init.lua" "$NVIM_DIR/"
    cp -R "$SOURCE_DIR/lua" "$NVIM_DIR/"
    cp -R "$SOURCE_DIR/lsp" "$NVIM_DIR/"
    cp "$SOURCE_DIR/VERSION" "$NVIM_DIR/"

    if [[ -f "$SOURCE_DIR/lazy-lock.json" ]]; then
        cp "$SOURCE_DIR/lazy-lock.json" "$NVIM_DIR/"
    else
        warn "lazy-lock.json was not found; plugins will resolve to their latest allowed versions"
    fi

    local file
    for file in init.lua lua lsp VERSION; do
        if [[ ! -e "$NVIM_DIR/$file" ]]; then
            die "$file was not installed correctly"
        fi
    done
}

parse_args "$@"

if [[ -z "$NVIM_DIR" || "$NVIM_DIR" == "/" || "$NVIM_DIR" == "$HOME" ]]; then
    die "refusing to install to '$NVIM_DIR'"
fi

# A symlinked config is a development setup: edits live in a checkout. Writing
# a standalone copy would silently detach it from that checkout.
if [[ -L "$NVIM_DIR" ]]; then
    die "$NVIM_DIR is a symlink; install.sh writes a standalone copy. Remove the symlink or set NVIM_DIR to a real directory."
fi

trap cleanup EXIT
# shellcheck disable=SC2154  # `code` is assigned inside the trap
trap 'code=$?; printf "Error: command failed on line %s (exit %s)\n" "$LINENO" "$code" >&2; exit "$code"' ERR

say "Perpend installer"
say ""

check_platform
check_neovim
check_optional_dependencies

resolve_source
validate_source

if [[ "$DRY_RUN" == "1" ]]; then
    report_plan
    exit 0
fi

install_config

PERPEND_VERSION="$(cat "$NVIM_DIR/VERSION")"

say ""
say "Perpend $PERPEND_VERSION installed successfully in $NVIM_DIR."
say ""
say "Open Neovim to bootstrap plugins:"
say "  nvim"
say ""
say "Then verify the installation with:"
say "  :Lazy"
say "  :checkhealth"
say ""
say "LSP servers must be installed on your \$PATH. Perpend does not use Mason."
