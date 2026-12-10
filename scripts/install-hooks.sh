#!/usr/bin/env bash
# Install the repository hooks. Hooks are committed under .githooks/ so every
# checkout gets the same gates.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
git -C "$root" config core.hooksPath .githooks
chmod +x "$root/.githooks/pre-commit" "$root/.githooks/commit-msg"
echo "Installed git hooks from .githooks (core.hooksPath)."
