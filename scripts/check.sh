#!/usr/bin/env bash

# Fast local validation for the repository. This does not install anything.
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

bash -n configure.sh macos.sh symlink.sh scripts/*.sh dots/.bashrc dots/.bash_profile dots/.shellrc
zsh -n dots/.zshrc dots/.zprofile dots/.aliases

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -S warning --shell=bash configure.sh macos.sh symlink.sh scripts/*.sh dots/.bashrc dots/.bash_profile
  # ShellCheck has no native Zsh mode; zsh -n above covers those files.
fi

if command -v tmux >/dev/null 2>&1; then
  tmp_home="$(mktemp -d)"
  tmux_socket="dotfiles-check-$$"
  cleanup() {
    HOME="$tmp_home" tmux -L "$tmux_socket" kill-server >/dev/null 2>&1 || true
    rm -rf "$tmp_home"
  }
  trap cleanup EXIT
  HOME="$tmp_home" tmux -L "$tmux_socket" -f "$ROOT_DIR/dots/.tmux.conf" start-server
  cleanup
  trap - EXIT
fi

printf '%s\n' 'dotfiles validation passed.'
