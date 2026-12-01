#!/usr/bin/env bash
# Install Claude Code on macOS with the official installer into ~/.local/bin.
# chezmoi runs this script one time. Claude Code updates itself.
set -e

if [ "$(uname -s)" != "Darwin" ]; then exit 0; fi

if [ -x "$HOME/.local/bin/claude" ] || command -v claude >/dev/null 2>&1; then exit 0; fi

curl -fsSL https://claude.ai/install.sh | bash
