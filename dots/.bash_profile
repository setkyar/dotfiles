# Bash login shells should load the same environment as interactive Bash.

for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [[ -x "$brew_bin" ]]; then
    eval "$("$brew_bin" shellenv)"
    break
  fi
done
unset brew_bin

[ -r "$HOME/.bashrc" ] && . "$HOME/.bashrc"
