#!/usr/bin/env bash
# Link my Claude Code settings into ~/.claude. Safe to run again.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source "$here/../link.sh"

link_file "$here/settings.json" "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json"
