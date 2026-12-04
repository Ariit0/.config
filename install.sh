#!/usr/bin/env bash
# Link this repo's terminal + git config into $HOME. Safe to re-run.
# Works on macOS, Linux and WSL (run it inside WSL on Windows).
set -euo pipefail
DEV_CONFIG="$(cd "$(dirname "$0")" && pwd)"

link() { # link <file in repo> <path in home>; backs up a real file once
  if [ -e "$2" ] && [ ! -L "$2" ]; then mv "$2" "$2.bak"; echo "backed up $2 -> $2.bak"; fi
  ln -sfn "$1" "$2"
  echo "linked $2"
}

# Terminal
link "$DEV_CONFIG/terminal/.wezterm.lua" "$HOME/.wezterm.lua"
link "$DEV_CONFIG/terminal/.tmux.conf" "$HOME/.tmux.conf"
link "$DEV_CONFIG/terminal/.tmux_help.sh" "$HOME/.tmux_help.sh"
# tmux plugin manager (needed by .tmux.conf); then press prefix + I in tmux to install plugins
[ -d "$HOME/.tmux/plugins/tpm" ] || git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"

# Prompt (style.sh) for whichever shell is the login shell
case "$(basename "${SHELL:-bash}")" in zsh) rc="$HOME/.zshrc" ;; *) rc="$HOME/.bashrc" ;; esac
touch "$rc"
if ! grep -qF 'terminal/style.sh' "$rc"; then
  echo "export DEV_CONFIG=\"$DEV_CONFIG\"; source \"\$DEV_CONFIG/terminal/style.sh\"" >> "$rc"
  echo "added prompt to $rc"
fi

# Git: include the shared config; ~/.gitconfig keeps machine-specific bits (user, credentials)
gitconfig="$DEV_CONFIG/git/.gitconfig"
if ! git config --global --get-all include.path | grep -qxF "$gitconfig"; then
  git config --global --add include.path "$gitconfig"
  echo "included $gitconfig in ~/.gitconfig"
fi

# WSL: WezTerm runs on Windows and reads %USERPROFILE%\.wezterm.lua, so point it at this repo
if grep -qi microsoft /proc/version 2>/dev/null; then
  win_home="$(wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')")"
  echo "return dofile([[$(wslpath -w "$DEV_CONFIG/terminal/.wezterm.lua")]])" > "$win_home/.wezterm.lua"
  echo "wrote $win_home/.wezterm.lua"
fi

echo "Done. Open a new terminal (or: source $rc)."
