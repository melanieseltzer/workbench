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
	echo "error   Homebrew is required. Install it from https://brew.sh if needed and make sure brew is on your PATH." >&2
	exit 1
fi

brewfile="$here/Brewfile"
cask_skip="${HOMEBREW_BUNDLE_CASK_SKIP:-}"

# Use Homebrew's Brewfile and cask loaders to resolve app destinations,
# including cask_args and any target rename in the cask definition.
external_casks=$(HOMEBREW_DEVELOPER=1 brew ruby -- - "$brewfile" <<'RUBY'
require "bundle/brewfile"
require "cask/cask_loader"
require "cask/pkg"

# Package-based casks such as Zoom record their app paths in macOS receipts.
def package_app_present?(cask)
  cask.artifacts.grep(Cask::Artifact::Uninstall).any? do |artifact|
    Array(artifact.directives[:pkgutil]).any? do |pattern|
      Cask::Pkg.all_matching(pattern, SystemCommand).any? do |package|
        package.pkgutil_bom_all.any? do |path|
          path.extname == ".app" && path.directory? &&
            path.dirname.ascend.none? { |parent| parent.extname == ".app" }
        end
      end
    end
  end
end

already_skipped = ENV.fetch("HOMEBREW_BUNDLE_CASK_SKIP", "").split
brewfile = Homebrew::Bundle::Brewfile.read(file: ARGV.fetch(0))
brewfile.entries.each do |entry|
  next unless entry.type == :cask
  next if already_skipped.include?(entry.name)

  args = entry.options.fetch(:args)
  explicit = {}
  explicit[:appdir] = args[:appdir] if args[:appdir].is_a?(String)
  explicit[:languages] = args[:language].split(",") if args[:language].is_a?(String)
  config = Cask::Config.new(explicit: explicit)
  cask = Cask::CaskLoader.load(entry.options.fetch(:full_name), config: config)
  next if cask.installed?

  apps = cask.artifacts.grep(Cask::Artifact::App)
  present = apps.any? { |app| app.target.directory? }
  present ||= apps.empty? && package_app_present?(cask)
  puts entry.name if present
rescue Cask::CaskError, Homebrew::UntrustedTapError
  # Bundle can install or trust a tap before resolving its casks.
  next
end
RUBY
)

while IFS= read -r cask; do
	[[ -n "$cask" ]] || continue
	printf 'skip    %s (already installed outside Homebrew)\n' "$cask"
	cask_skip="$cask_skip $cask"
done <<< "$external_casks"

HOMEBREW_BUNDLE_CASK_SKIP="$cask_skip" brew bundle --file "$brewfile" --no-upgrade
