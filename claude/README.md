# claude

Settings specific to Claude Code. `install.sh` links [`settings.json`](./settings.json) to `~/.claude/settings.json`. If that path is already a real file, it moves it aside to a `.backup-<timestamp>` file first.

Because the file is a link, settings Claude Code saves, like a permission you allow for good, show up here as changes. Commit the ones worth keeping and discard the rest with `git checkout -- claude/settings.json`.

Keep machine-specific paths out of the permission list. They break on the next machine.

Claude Code and Codex share the instructions in [`agents/`](../agents) and the skills in [`skills/`](../skills).
