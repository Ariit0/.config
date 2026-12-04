# .ariito

Personal dev config. This repo is the source of truth: `install.sh` symlinks or includes everything, so editing a file here changes every machine after a `git pull`.

## Install

```sh
git clone <this repo> ~/_dev/.config
cd ~/_dev/.config && ./install.sh
```

| OS      | Where to run it           | Shell it configures |
|---------|---------------------------|---------------------|
| macOS   | any terminal              | `~/.zshrc`          |
| Ubuntu  | any terminal              | `~/.bashrc`         |
| Windows | **inside WSL** (Ubuntu)   | `~/.bashrc` in WSL  |

The script picks the rc file from `$SHELL`. You can run it again safely: it skips anything already set up. If a real file is in the way, the script moves it to `<file>.bak` first.

## What it sets up

**WezTerm** (`terminal/.wezterm.lua` → `~/.wezterm.lua`)
- On WSL, WezTerm runs on Windows and reads `%USERPROFILE%\.wezterm.lua`. The script writes a one-line stub there that loads this repo's file through `\\wsl.localhost\...`.
- Every WezTerm window opens in tmux, attaching to the `main` session if it's already running. On Windows it opens tmux inside the default WSL distro.
- Font: **Hack** (`brew install --cask font-hack` on macOS). On Windows, install it on the Windows side, not in WSL: download the zip from https://github.com/source-foundry/Hack/releases, select the `.ttf` files, right-click → **Install for all users**, then restart WezTerm. Without Hack, WezTerm falls back to its built-in JetBrains Mono.
- Reload after an edit with `Ctrl+Shift+R`.

**Prompt** (`terminal/style.sh`)
- The script appends one line to your rc file: `export DEV_CONFIG=...; source "$DEV_CONFIG/terminal/style.sh"`.
- `style.sh` sets the same prompt in bash and zsh: `[user@host dir (branch) [aws-profile] [tf:workspace]]`.

**tmux** (`terminal/.tmux.conf` and the `.tmux_help.sh` cheat sheet → `~/`, opened with prefix then `h`)
- Install tmux first (`brew install tmux` / `sudo apt install tmux`). The script downloads the tmux plugin manager; inside tmux, press prefix then `I` once to install the plugins.

**Git** (`git/.gitconfig`)
- Added to `~/.gitconfig` as an `[include]`, which gives you the shared aliases (`lg`, `tree`, `re`, `pf`, …) and settings.
- Keep machine-specific settings in `~/.gitconfig` itself: `user.name`, `user.email` and credential helpers.

## Migrating an existing machine

Delete any old prompt lines from `~/.zshrc` or `~/.bashrc`, such as `source ~/.config/terminal/git-prompt.sh` or a hand-written `PS1=...`, so they don't override `style.sh`. Run `install.sh` once you've removed them.

## Updating the config

- **Change an existing file:** edit it here, then commit and push. Other machines just `git pull`.
- **Add a new file:** put it in the repo, add a `link "$DEV_CONFIG/<file>" "$HOME/<where>"` line to `install.sh`, then commit and push. Other machines run `git pull && ./install.sh`.
- **More WezTerm settings:** add them to `terminal/.wezterm.lua`.
