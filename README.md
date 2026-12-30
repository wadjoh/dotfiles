# dotfiles

My shell and app setup for macOS and CachyOS, managed with [mise](https://mise.jdx.dev/dotfiles.html).

Files under `home/` are symlinked to the same path under `~`. Editing a file in either place edits the repo, so `git status` shows the change. If an app replaces a link with a real file, `mise dot status` reports it.

## Set up a machine

The repo must live at `~/code/dotfiles`.

1. Install mise 2026.12.21 or newer. Use `sudo pacman -S mise` on CachyOS or `brew install mise` on macOS.
2. Clone the repo and point mise at it:

   ```sh
   git clone https://github.com/wadjoh/dotfiles.git ~/code/dotfiles
   mkdir -p ~/.config/mise/conf.d
   ln -s ~/code/dotfiles/personal.toml ~/.config/mise/conf.d/10-personal.toml
   ```

3. Preview, then apply:

   ```sh
   mise bootstrap --dry-run
   mise bootstrap
   ```

If a real file is already where a link should go, mise stops and lists it. `mise bootstrap --force-dotfiles` moves those files to `~/.local/state/mise/dotfiles-backups/` and links over them.

## Day to day

| Task | Command |
|---|---|
| Get changes from another machine | `git -C ~/code/dotfiles pull`, then `mise dot apply` |
| Start managing a file | `mise dot add --group personal ~/.config/foo/config` |
| Link files added to `home/` by hand | `mise dot apply` |
| Check links | `mise dot status` |
| Install newly declared packages | `mise bootstrap packages apply` |

Removing a package from `personal.toml` does not uninstall it.

## Add a work or machine-specific repo

A second repo adds to this one without changing it. It needs its own TOML file and its own `home/` tree:

```toml
# ~/code/work-dotfiles/work.toml
[dotfile_groups.work]
root = "~/code/work-dotfiles/home"

[bootstrap.packages]
"brew:kubectl" = { os = "macos" }
```

Link it next to the personal file:

```sh
ln -s ~/code/work-dotfiles/work.toml ~/.config/mise/conf.d/50-work.toml
mise bootstrap
```

These files in its `home/` tree are picked up with no change here:

| File | Effect |
|---|---|
| `.custom.zshrc` | Sourced near the end of `.zshrc` |
| `.config/zsh/conf.d/*.zsh` | Sourced before the first prompt, so only in interactive shells. Put `PATH` and environment variables in `.custom.zshrc` |
| `.config/git/local.gitconfig` | Included last, so it overrides `.gitconfig` |

Two repos cannot manage the same file. mise reports the conflict and writes nothing.

## Move a machine off chezmoi

1. If `~/code/dotfiles` already exists, move it aside. History was rewritten, so clone again and never push from or pull into an old clone.
2. Set up the machine with the steps above, using `mise bootstrap --force-dotfiles`.
3. Open a new shell and check that it works.
4. Run `chezmoi purge` to delete the old chezmoi source and state, then uninstall chezmoi.
5. Delete the files chezmoi copied into your home directory, which `chezmoi purge` leaves behind: `~/README.md`, `~/CLAUDE.md`, `~/.Brewfile`, `~/.vscode.Brewfile`, `~/.config/vscode`, `~/.config/iterm`, and the VS Code and iTerm2 links under `~/Library`.

## Optional

`sh ~/code/dotfiles/scripts/keyd-setup.sh` remaps keys on CachyOS to behave like macOS.

## Font

[MonoLisa](https://www.monolisa.dev/), patched with [Nerd Font icons](https://github.com/daylinmorgan/monolisa-nerdfont-patch).
