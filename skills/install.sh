#!/usr/bin/env bash
# Link each skills/<name> folder into Claude Code's skills directory.
# Run it again after you add a skill. It never replaces a real folder.
set -euo pipefail

skills="$(cd "$(dirname "$0")" && pwd)"
target="${CLAUDE_SKILLS_DIR:-${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills}"
mkdir -p "$target"

for dir in "$skills"/*/; do
	name="$(basename "$dir")"
	link="$target/$name"
	if [ -L "$link" ]; then
		ln -sfn "${dir%/}" "$link"
		echo "ok      $name"
	elif [ -e "$link" ]; then
		echo "skip    $name: $link is a real folder. Move it out of the way, then run this again"
	else
		ln -s "${dir%/}" "$link"
		echo "link    $name"
	fi
done
