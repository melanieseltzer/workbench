#!/usr/bin/env bash
# Link each skill into Claude Code and Codex.
# Run it again after you add a skill. It never replaces a real folder.
set -euo pipefail

skills="$(cd "$(dirname "$0")" && pwd)"
claude_target="${CLAUDE_SKILLS_DIR:-${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills}"
codex_target="$HOME/.agents/skills"

for target in "$claude_target" "$codex_target"; do
	mkdir -p "$target"
	for dir in "$skills"/*/; do
		name="$(basename "$dir")"
		link="$target/$name"
		if [ -L "$link" ]; then
			ln -sfn "${dir%/}" "$link"
			echo "ok      $link"
		elif [ -e "$link" ]; then
			echo "skip    $link exists. Move it out of the way, then run this again"
		else
			ln -s "${dir%/}" "$link"
			echo "link    $link"
		fi
	done
done
