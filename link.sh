# Loaded by the folders' install.sh scripts. Not run on its own.

# link_file <source> <target>
# Replace symlinks; preserve real files and directories as backups.
link_file() {
  local src="$1" dest="$2" backup base n=0 old
  if [ ! -e "$src" ]; then
    echo "error   missing source: $src" >&2
    return 1
  fi
  mkdir -p "$(dirname "$dest")" || return 1
  if [ -L "$dest" ]; then
    old="$(readlink "$dest")" || return 1
    if [ "$old" = "$src" ]; then
      echo "ok      $dest"
      return 0
    fi
    # Unlink explicitly so BSD ln cannot follow a directory symlink.
    rm "$dest" || return 1
    if ! ln -s "$src" "$dest"; then
      ln -s "$old" "$dest" || true
      return 1
    fi
    echo "relink  $dest"
  elif [ -e "$dest" ]; then
    base="$dest.backup-$(date +%Y%m%d%H%M%S)"
    backup="$base"
    while [ -e "$backup" ] || [ -L "$backup" ]; do
      n=$((n + 1))
      backup="$base-$n"
    done
    mv "$dest" "$backup" || return 1
    if ! ln -s "$src" "$dest"; then
      mv "$backup" "$dest" || true
      return 1
    fi
    echo "link    $dest (moved the old one to $backup)"
  else
    ln -s "$src" "$dest" || return 1
    echo "link    $dest"
  fi
}
