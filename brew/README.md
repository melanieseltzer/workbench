# brew

Command-line tools and apps, installed with Homebrew from the [`Brewfile`](./Brewfile). macOS only. VS Code extensions come from VS Code Settings Sync instead.

`install.sh` runs `brew bundle --no-upgrade`. This installs missing packages and skips Bundle's usual upgrades. Homebrew can still upgrade an installed package if a new install needs a newer version. Set up Homebrew first using the [root README](../README.md).

To add something, add a line to the `Brewfile` and run `brew/install.sh`.

To update installed packages, run `brewup` (an alias defined in the Zsh configuration). Apps with built-in automatic updates can continue updating themselves.

To see what's on this machine but missing from the file:

```bash
brew bundle cleanup --file brew/Brewfile
```

That command only lists. Add `--force` and it uninstalls them.
