#!/usr/bin/env bash
# Make every agent session load my preferences: link AGENTS.md to the global
# instruction file of each tool. Safe to run again.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source "$here/../link.sh"

link_file "$here/AGENTS.md" "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md"
link_file "$here/AGENTS.md" "${CODEX_HOME:-$HOME/.codex}/AGENTS.md"
