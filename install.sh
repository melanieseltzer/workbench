#!/usr/bin/env bash
# Install modules in dependency order. Safe to run again.
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"

for component in brew config claude context skills; do
  echo "== $component"
  "$repo/$component/install.sh"
done
