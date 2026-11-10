#!/bin/bash
# Set up zsh and link this configuration into ~.
# Safe to run again: each install is skipped when it's already there.
set -euo pipefail

CONFIG_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
ZSH_CUSTOM_PLUGINS=".oh-my-zsh/custom/plugins"
source "$CONFIG_DIR/../link.sh"

####################
# Installations
####################

# oh-my-zsh (KEEP_ZSHRC stops it replacing ~/.zshrc; the link below sets it anyway)
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# pure prompt
if [ ! -d "$HOME/.zsh/pure" ]; then
  mkdir -p "$HOME/.zsh"
  git clone https://github.com/sindresorhus/pure.git "$HOME/.zsh/pure"
fi

# zsh-syntax-highlighting plugin
if [ ! -d "$HOME/$ZSH_CUSTOM_PLUGINS/zsh-syntax-highlighting" ]; then
  git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$HOME/$ZSH_CUSTOM_PLUGINS/zsh-syntax-highlighting"
fi

####################
# Links
####################

# Explicit source-to-destination mappings.
link_file "$CONFIG_DIR/git/gitconfig" "$HOME/.gitconfig"
link_file "$CONFIG_DIR/git/gitignore" "$HOME/.gitignore_global"
link_file "$CONFIG_DIR/hyper/hyper.js" "$HOME/.hyper.js"
link_file "$CONFIG_DIR/zsh/zshrc" "$HOME/.zshrc"
link_file "$CONFIG_DIR/zsh/plugins/git-auto-status/git-auto-status.plugin.zsh" \
  "$HOME/$ZSH_CUSTOM_PLUGINS/git-auto-status/git-auto-status.plugin.zsh"

# Karabiner replaces its JSON file when saving; link the directory instead.
link_file "$CONFIG_DIR/karabiner" "$HOME/.config/karabiner"

# Link the global mise configuration and install only its declared tools.
link_file "$CONFIG_DIR/mise/config.toml" "${XDG_CONFIG_HOME:-$HOME/.config}/mise/config.toml"
if command -v mise >/dev/null 2>&1; then
  (cd "$HOME" && mise install)
else
  echo "skip    mise not installed; run brew/install.sh first" >&2
fi
