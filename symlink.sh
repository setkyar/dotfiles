#!/usr/bin/env bash

# Link repository-managed files into $HOME while preserving existing files.
set -Eeuo pipefail
IFS=$'\n\t'

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

link_dotfile() {
  local name="$1"
  local source="$DOTFILES_DIR/dots/$name"
  local destination="$HOME/$name"
  local backup
  local suffix=0

  [[ -e "$source" ]] || {
    printf 'error: missing source file %s\n' "$source" >&2
    return 1
  }

  if [[ -L "$destination" && "$(readlink "$destination")" == "$source" ]]; then
    printf 'unchanged %s\n' "$destination"
    return 0
  fi

  if [[ -L "$destination" ]]; then
    rm "$destination"
  elif [[ -e "$destination" ]]; then
    backup="$destination.backup.$(date +%Y%m%d%H%M%S)"
    while [[ -e "$backup" || -L "$backup" ]]; do
      suffix=$((suffix + 1))
      backup="$destination.backup.$(date +%Y%m%d%H%M%S).$suffix"
    done
    mv "$destination" "$backup"
    printf 'backed up %s to %s\n' "$destination" "$backup"
  fi

  ln -s "$source" "$destination"
  printf 'linked %s -> %s\n' "$destination" "$source"
}

for dotfile in \
  .aliases \
  .hammerspoon \
  .shellrc \
  .bashrc \
  .bash_profile \
  .zshrc \
  .zprofile \
  .vimrc \
  .tmux.conf \
  .alacritty.toml; do
  link_dotfile "$dotfile"
done
