# dotfiles

macOS workstation configuration for shells, tmux, Vim, Alacritty, and a
Homebrew-managed toolset.

## Installation

```sh
git clone git@github.com:setkyar/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./configure.sh
```

`configure.sh`:

- checks for the Xcode Command Line Tools and Homebrew;
- installs the reviewed dependencies in [`Brewfile`](./Brewfile);
- skips third-party taps by default; enable them only after reviewing
  [`Brewfile.third-party`](./Brewfile.third-party);
- installs Oh My Zsh without replacing the managed `.zshrc`;
- installs vim-plug if it is missing;
- creates common work directories; and
- links managed files with [`symlink.sh`](./symlink.sh), backing up existing
  regular files first.

Optional actions:

```sh
DOTFILES_CLONE_BIN=1 ./configure.sh         # clone ~/bin over SSH
DOTFILES_INSTALL_NODE_LTS=1 ./configure.sh   # install the current Node LTS with nvm
DOTFILES_INSTALL_THIRD_PARTY=1 ./configure.sh # install reviewed custom taps
./macos.sh                                  # apply macOS preferences
./scripts/setup-desktop-shortcuts.sh        # Control+1 through Control+9 for Spaces
./scripts/sidebar.sh                         # add configured folders to Finder
./scripts/set_alfred_hotkey.sh              # disable Spotlight Cmd+Space
```

Run `brew bundle check --file=Brewfile` to audit the installed toolset. Do not
run `brew bundle cleanup` without reviewing what it would remove. Before using
the optional third-party file, inspect and explicitly trust only the formulas
you want:

```sh
brew trust --formula infisical/get-cli/infisical
brew trust --formula supabase/tap/supabase
```

Then run `DOTFILES_INSTALL_THIRD_PARTY=1 ./configure.sh`.

Repository-only validation is available with:

```sh
./scripts/check.sh
```

## Local configuration

Machine-specific aliases belong in `~/.aliases.local`. API keys used by the
`zai`, `zyolo`, `kimi`, and `k2d` helpers must be exported as environment
variables (`ZAI_API_KEY` and `MOONSHOT_API_KEY`) and must never be committed.

Project-specific tmux settings can remain in `~/.tmux.conf.local`. The tracked
shell files avoid hard-coded usernames and version-specific Caskroom paths.

## Notes

- Homebrew renamed `google-cloud-sdk` to `gcloud-cli`, removed `sequel-pro`,
  and renamed the `windsurf` cask to `devin-desktop`; the Brewfile uses the
  current names.
- Alacritty is retained for the existing configuration, although Homebrew
  currently marks its cask deprecated because of a Gatekeeper issue. Reassess
  that entry if Homebrew disables it.
- Control+1 through Control+9 Space switching is backed by Hammerspoon because
  current macOS releases may ignore programmatically-created native shortcuts.
  The setup script still configures the native entries as a fallback and creates
  any missing Spaces. Hammerspoon requires macOS Accessibility permission once.
- The tmux configuration uses tmux 3.x options and keeps the original vi-style
  navigation and pane-management workflow.
