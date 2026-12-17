# config

Application and development environment configuration, linked into `~`.

## Conventions

- Organize configuration by application or tool.
- Omit leading dots from source filenames where possible.
- Symlink individual configuration files by default.
- Symlink entire directories only when required by the application or when their entire contents are intentionally managed.
- Keep application-generated state, caches, credentials, and installed dependencies outside the repository.

Karabiner is an exception: its configuration directory is symlinked to support reliable configuration saving and automatic reloading.

## Setup

The root [`install.sh`](../install.sh) runs this folder's `install.sh` for you. To set up the configuration alone, run `config/install.sh` from anywhere. It's safe to run again, for example after moving the repo, and it skips anything already installed.

For secrets and per-machine settings, copy `.example.env` to `.env` in this folder. Git ignores `.env`, and `.zshrc` loads it.

## What `install.sh` does

Installs:

- [oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh)
- [Pure prompt](https://github.com/sindresorhus/pure)
- [zsh-syntax-highlighting plugin](https://github.com/zsh-users/zsh-syntax-highlighting/blob/master/INSTALL.md#with-a-plugin-manager)
- [Git auto-status plugin](https://gist.github.com/melanieseltzer/abdea08faa0f6b7fe932e3c06f93d49c), which shows `git status` after successful `add`, `rm`, `reset`, `commit`, and `fetch` commands.

If `~/.oh-my-zsh` exists without `oh-my-zsh.sh`, the installer moves it to `~/.oh-my-zsh.backup-<timestamp>` before reinstalling. Recover any local customizations from that backup.

If the Pure or zsh-syntax-highlighting checkout is missing its main plugin file, the installer backs up the existing path before cloning a fresh copy.

The installer downloads Git auto-status to `~/.oh-my-zsh/custom/plugins/git-auto-status/git-auto-status.plugin.zsh` and verifies it before installation. It backs up local files that differ from the pinned version. To update the plugin, change the revision in the download URL and update its SHA-256 checksum in [`install.sh`](./install.sh).

Links into `~`, so edits here take effect without copying anything:

- `zsh/zshrc` → `~/.zshrc`
- `git/gitconfig` → `~/.gitconfig`
- `git/gitignore` → `~/.gitignore_global`
- `hyper/hyper.js` → `~/.hyper.js`, adapted from [Hyper's default configuration](https://github.com/vercel/hyper/blob/v3.4.1/app/config/config-default.js). The [upstream license](./hyper/LICENSE) applies to the Hyper code.
- `mise/config.toml` → `${XDG_CONFIG_HOME:-$HOME/.config}/mise/config.toml`
- the Karabiner folder, `.config/karabiner`. Karabiner's automatic configuration backups in `automatic_backups/` are excluded from Git.

If one of those paths is already a real file or folder, it's moved aside to `<name>.backup-<timestamp>` first.

If Karabiner was running during the install, quit and reopen it so it reads the linked folder.

Node, pnpm and other runtimes come from [mise](https://mise.jdx.dev), which [`brew/`](../brew) installs and `.zshrc` turns on. After linking the global configuration, the installer runs `mise install` from your home directory if `mise` is on your `PATH`. This uses the linked configuration and any other mise configuration active there. The global defaults are Node LTS and the latest pnpm. Projects can override them.
