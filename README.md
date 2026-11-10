# workbench

Everything I set up before I start working: configuration, apps, agent preferences, settings and skills.

**The goal:** I can throw this laptop away and be working on a new one after one clone, one `install.sh`, and the short list of manual steps below. If something on this laptop would hurt to lose, it belongs here.

## What's here

| Folder | What it is |
| --- | --- |
| [`brew`](./brew) | Command-line tools and apps, from a Brewfile. |
| [`claude`](./claude) | Claude Code settings, linked into `~/.claude/`. |
| [`context`](./context) | How I like to work, in one `AGENTS.md` that Claude Code and Codex both load. |
| [`config`](./config) | Shell, git and terminal config, linked into `~`. |
| [`skills`](./skills) | Personal agent skills, linked into `~/.claude/skills/`. |

Each folder has its own README.

## Setting up a new machine

### Before cloning

1. Install [Homebrew](https://brew.sh).
2. Add an SSH key to GitHub.

### Clone and install

```bash
git clone git@github.com:melanieseltzer/workbench.git ~/Repos/workbench
~/Repos/workbench/install.sh
```

The root `install.sh` runs the module installers in explicit dependency order (brew, config, claude, context, skills). Each one is safe to run again, so run it after pulling changes too. To set up one folder only, run its own `install.sh`.

No install script deletes a file. When a path it links to is already a real file, it moves the file aside to `<name>.backup-<timestamp>` first.

### After installing

1. Open a new terminal, so zsh loads the new `.zshrc`.
2. Sign in to the tools: `gh auth login`, then `claude`.
3. Turn on VS Code Settings Sync with the `melanieseltzer` GitHub account. It brings back VS Code's settings, keybindings and extensions, which this repo doesn't hold.
4. Copy `config/.example.env` to `config/.env` and fill in what you need.

Node and pnpm are installed automatically from `config/mise/config.toml`.

## Not automated yet

These still happen by hand or live only on the current laptop. Move each one into the repo when you can, then delete it from this list.

- macOS settings, like the Dock, key repeat and trackpad.
- `~/.ssh/config`.
