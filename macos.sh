#!/usr/bin/env bash

# macOS preferences that are safe to reapply.
set -Eeuo pipefail

if [[ "$(uname -s)" != Darwin ]]; then
  printf 'error: macos.sh supports macOS only.\n' >&2
  exit 1
fi

# Medium Finder sidebar icons.
defaults write NSGlobalDomain NSTableViewDefaultSizeMode -int 2

# Faster key repeat and no press-and-hold accent popup.
defaults write -g InitialKeyRepeat -int 15
defaults write -g KeyRepeat -int 2
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false

# Smaller Dock icons and reduced motion.
defaults write com.apple.dock tilesize -int 36
defaults write NSGlobalDomain com.apple.accessibility.reduceMotionEnabled -bool true

# These processes restart automatically; they may not be running in every
# session, so a missing process is not an error.
killall Dock >/dev/null 2>&1 || true
