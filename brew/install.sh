#!/usr/bin/env bash
# Install everything in the Brewfile. macOS only.
# Safe to run again: skips already installed packages.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"

if [[ "$OSTYPE" != darwin* ]]; then
	echo "skip    not macOS"
	exit 0
fi

if ! command -v brew >/dev/null 2>&1; then
	echo "skip    Homebrew isn't installed. Install it from https://brew.sh, then run this again."
	exit 0
fi

brew bundle --file "$here/Brewfile" --no-upgrade
