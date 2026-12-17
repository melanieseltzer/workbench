#!/bin/bash
# Set up zsh and link this configuration into ~.
# Safe to run again: each install is skipped when it's already there.
set -euo pipefail

CONFIG_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
OH_MY_ZSH="$HOME/.oh-my-zsh"
ZSH_CUSTOM_PLUGINS="$OH_MY_ZSH/custom/plugins"
source "$CONFIG_DIR/../link.sh"

####################
# Installations
####################

# Download before moving an incomplete installation aside.
if [ ! -f "$OH_MY_ZSH/oh-my-zsh.sh" ]; then
  installer="$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  if [ -e "$OH_MY_ZSH" ] || [ -L "$OH_MY_ZSH" ]; then
    backup="$(backup_path "$OH_MY_ZSH")"
    echo "backup  incomplete Oh My Zsh installation moved to $backup"
  fi
  ZSH="$OH_MY_ZSH" KEEP_ZSHRC=yes sh -c "$installer" "" --unattended
  if [ ! -f "$OH_MY_ZSH/oh-my-zsh.sh" ]; then
    echo "error   Oh My Zsh installer did not create $OH_MY_ZSH/oh-my-zsh.sh" >&2
    exit 1
  fi
fi

install_zsh_plugin() {
  local url="$1" dir="$2" entry="$3" backup
  if [ -f "$dir/$entry" ]; then
    return 0
  fi
  if [ -e "$dir" ] || [ -L "$dir" ]; then
    backup="$(backup_path "$dir")"
    echo "backup  incomplete plugin at $dir moved to $backup"
  fi
  mkdir -p "$(dirname "$dir")"
  git clone "$url" "$dir"
  if [ ! -f "$dir/$entry" ]; then
    echo "error   plugin checkout did not contain $dir/$entry" >&2
    return 1
  fi
}

install_zsh_plugin https://github.com/sindresorhus/pure.git \
  "$HOME/.zsh/pure" prompt_pure_setup
install_zsh_plugin https://github.com/zsh-users/zsh-syntax-highlighting.git \
  "$ZSH_CUSTOM_PLUGINS/zsh-syntax-highlighting" zsh-syntax-highlighting.plugin.zsh

install_git_auto_status() (
  url="https://gist.githubusercontent.com/melanieseltzer/abdea08faa0f6b7fe932e3c06f93d49c/raw/60d036c575c0a85ea241c64686e0bc7e6d1b0e77/git-auto-status.plugin.zsh"
  checksum="603a7113b19af8b92c44cc2d1fc8cd6a6df179afeb49a4cd6347039406f56065"
  dest="$ZSH_CUSTOM_PLUGINS/git-auto-status/git-auto-status.plugin.zsh"
  backup=""

  if [ -f "$dest" ] && [ ! -L "$dest" ]; then
    actual="$(shasum -a 256 < "$dest")"
    if [ "${actual%% *}" = "$checksum" ]; then
      return 0
    fi
  fi

  mkdir -p "$(dirname "$dest")"
  download="$(mktemp "$dest.download.XXXXXXXX")"
  trap 'rm -f "$download"' EXIT
  curl -fsSL "$url" -o "$download"
  actual="$(shasum -a 256 < "$download")"
  if [ "${actual%% *}" != "$checksum" ]; then
    echo "error   Git auto-status download did not match its pinned checksum" >&2
    return 1
  fi
  zsh -n "$download"

  # Back up files and directories. mv can replace file symlinks directly.
  if [ -d "$dest" ] || { [ -e "$dest" ] && [ ! -L "$dest" ]; }; then
    backup="$(backup_path "$dest")"
  fi
  if ! mv -f "$download" "$dest"; then
    if [ -n "$backup" ]; then
      mv "$backup" "$dest" || true
    fi
    return 1
  fi
  if [ -n "$backup" ]; then
    echo "backup  previous Git auto-status plugin moved to $backup"
  fi
  echo "install $dest"
)

install_git_auto_status

####################
# Links
####################

# Explicit source-to-destination mappings.
link_file "$CONFIG_DIR/git/gitconfig" "$HOME/.gitconfig"
link_file "$CONFIG_DIR/git/gitignore" "$HOME/.gitignore_global"
link_file "$CONFIG_DIR/hyper/hyper.js" "$HOME/.hyper.js"
link_file "$CONFIG_DIR/zsh/zshrc" "$HOME/.zshrc"

# Karabiner replaces its JSON file when saving; link the directory instead.
link_file "$CONFIG_DIR/karabiner" "$HOME/.config/karabiner"

# Link the global mise configuration and install the tools active in $HOME.
link_file "$CONFIG_DIR/mise/config.toml" "${XDG_CONFIG_HOME:-$HOME/.config}/mise/config.toml"
if command -v mise >/dev/null 2>&1; then
  (cd "$HOME" && mise install)
else
  echo "skip    mise not installed; run brew/install.sh first" >&2
fi
