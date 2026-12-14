# Inspired by Oleksandr Shybystyi's git-auto-status plugin.
# https://gist.github.com/oshybystyi/475ee7768efc03727f21
# The original status check could hide a failed Git command. Run the check
# only after success and preserve the exit code of the command the user ran.

gitPreAutoStatusCommands=(
  add
  rm
  reset
  commit
  fetch
)

git() {
  command git "$@" || return $?

  local subcommand
  for subcommand in "${gitPreAutoStatusCommands[@]}"; do
    if [[ "${1:-}" == "$subcommand" ]]; then
      command git status || true
      break
    fi
  done
  return 0
}
