#!/usr/bin/env bash

# Set up the macOS workstation without overwriting credentials or repeatedly
# appending generated lines to shell startup files.
set -Eeuo pipefail
IFS=$'\n\t'

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

fail() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

if [[ "$(uname -s)" != Darwin ]]; then
  fail 'configure.sh supports macOS only.'
fi

if ! xcode-select -p >/dev/null 2>&1; then
  printf '%s\n' 'Xcode Command Line Tools are required. Starting the installer…'
  xcode-select --install || true
  printf '%s\n' 'Finish the macOS installer, then run ./configure.sh again.'
  exit 1
fi

# Locate Homebrew before using it. The installer does not always update PATH in
# the current shell, so check both supported default prefixes explicitly.
BREW_BIN="$(command -v brew || true)"
if [[ -z "$BREW_BIN" ]]; then
  printf '%s\n' 'Homebrew is not installed. Installing it now…'
  /bin/bash -c "$(curl --fail --silent --show-error --location https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$candidate" ]]; then
      BREW_BIN="$candidate"
      break
    fi
  done
fi

[[ -x "$BREW_BIN" ]] || fail 'Homebrew could not be found after installation.'
eval "$("$BREW_BIN" shellenv)"

printf '%s\n' 'Installing Homebrew dependencies from Brewfile…'
"$BREW_BIN" bundle install --file="$DOTFILES_DIR/Brewfile"

if [[ "${DOTFILES_INSTALL_THIRD_PARTY:-0}" == 1 ]]; then
  printf '%s\n' 'Installing explicitly enabled third-party Homebrew dependencies…'
  "$BREW_BIN" bundle install --file="$DOTFILES_DIR/Brewfile.third-party"
else
  printf '%s\n' 'Skipping third-party taps. Set DOTFILES_INSTALL_THIRD_PARTY=1 after reviewing Brewfile.third-party.'
fi

# Oh My Zsh is useful here, but must not replace the repository-managed zshrc.
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  printf '%s\n' 'Installing Oh My Zsh…'
  KEEP_ZSHRC=yes CHSH=no RUNZSH=no \
    sh -c "$(curl --fail --silent --show-error --location https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# Install vim-plug only when it is missing. Plugins themselves can then be
# managed from .vimrc with :PlugInstall.
VIM_PLUG="$HOME/.vim/autoload/plug.vim"
if [[ ! -f "$VIM_PLUG" ]]; then
  printf '%s\n' 'Installing vim-plug…'
  mkdir -p "$(dirname "$VIM_PLUG")"
  curl --fail --silent --show-error --location \
    --output "$VIM_PLUG" \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
fi

mkdir -p "$HOME/.nvm" "$HOME/work" "$HOME/explore-code"

# The personal ~/bin repository is intentionally opt-in. A bootstrap script
# should not block on SSH credentials or clone private material unexpectedly.
if [[ "${DOTFILES_CLONE_BIN:-0}" == 1 && ! -e "$HOME/bin" ]]; then
  git clone git@github.com:setkyar/bin.git "$HOME/bin"
fi
if [[ -d "$HOME/bin" ]]; then
  touch "$HOME/bin/llm.env"
  chmod 600 "$HOME/bin/llm.env"
fi

"$DOTFILES_DIR/symlink.sh"

if [[ "${DOTFILES_INSTALL_NODE_LTS:-0}" == 1 ]]; then
  export NVM_DIR="$HOME/.nvm"
  # shellcheck disable=SC1091
  . "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
  nvm install --lts
fi

printf '\n%s\n' 'Setup complete.'
printf '%s\n' 'Open a new terminal, then run `brew bundle check --file=Brewfile` to verify it.'
printf '%s\n' 'Git identity and API credentials were intentionally not modified.'
