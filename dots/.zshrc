# Zsh interactive configuration.

export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_THEME="robbyrussell"
plugins=(git)
HIST_STAMPS="yyyy-mm-dd"

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

[[ -r "$HOME/.shellrc" ]] && source "$HOME/.shellrc"
[[ -r "$HOME/.aliases" ]] && source "$HOME/.aliases"

# Homebrew's plugin is intentionally sourced directly; it is not an Oh My Zsh
# plugin and should not be added to the `plugins` array.
if [[ -n "${HOMEBREW_PREFIX:-}" && -r "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi
