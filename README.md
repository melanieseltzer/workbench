# workbench

My macOS development setup. It includes apps, dotfiles, and shared instructions and skills for Claude Code and Codex.

**The goal:** Get up and running on a new machine with one clone, one `install.sh`, and a short list of manual setup steps.

## What's here

| Folder | What it is |
| --- | --- |
| [`brew`](./brew) | Command-line tools and apps, from a Brewfile. |
| [`claude`](./claude) | Claude Code-specific settings. |
| [`agents`](./agents) | Shared instructions for Claude Code and Codex. |
| [`config`](./config) | Shell, Git and terminal configuration, linked into `~`. |
| [`skills`](./skills) | Personal skills for Claude Code and Codex. |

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

The root `install.sh` runs the module installers in explicit dependency order (brew, config, claude, agents, skills). Each installer is safe to run again, including after pulling changes. To set up an individual module, run its own `install.sh`.

When linking config files or agent instructions, the installers back up a regular file or directory at the destination to `<name>.backup-<timestamp>`. They replace symlinks that point elsewhere without backing them up.

Review the [shell configuration](./config/zsh/zshrc) before linking it. Its `cde` alias starts Claude Code with permission prompts bypassed. Run `claude` for the normal permission prompts.

### After installing

1. Open a new terminal to load the updated `.zshrc`.
2. Create `~/.gitconfig.local` with a Git identity:

   ```ini
   [user]
       name = Your Name
       email = Your Email
   ```

   The shared Git configuration includes this file automatically, allowing for different Git identities and machine-specific overrides across personal and work machines.
3. Authenticate with GitHub CLI (`gh auth login`) and Claude Code (`claude`).
4. Enable VS Code Settings Sync to restore settings, keybindings and extensions.
5. (Optional) Copy `config/.example.env` to `config/.env` for secrets and machine-specific environment variables. This file is ignored by Git and sourced automatically by `.zshrc`.

If `mise` is on your `PATH`, the installer installs the tools selected by your active mise configuration in your home directory. The defaults in [`config/mise/config.toml`](./config/mise/config.toml) are Node LTS and the latest pnpm.
