# Loaded by the folders' install.sh scripts. Not run on its own.

# Move an existing path aside and print the backup path.
backup_path() {
  local path="$1" backup base n=0
  base="$path.backup-$(date +%Y%m%d%H%M%S)" || return 1
  backup="$base"
  while [ -e "$backup" ] || [ -L "$backup" ]; do
    n=$((n + 1))
    backup="$base-$n"
  done
  mv "$path" "$backup" || return 1
  printf '%s\n' "$backup"
}

# link_file <source> <target>
# Replace symlinks; preserve real files and directories as backups.
link_file() {
  local src="$1" dest="$2" backup old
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
    backup="$(backup_path "$dest")" || return 1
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
