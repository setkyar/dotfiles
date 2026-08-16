#!/usr/bin/env bash

# Disable Spotlight's Cmd+Space shortcut and open Alfred's preferences.
# Alfred still requires Accessibility permission and may need the hotkey set
# manually after an Alfred update.
set -Eeuo pipefail

if [[ "$(uname -s)" != Darwin ]]; then
  printf 'error: set_alfred_hotkey.sh supports macOS only.\n' >&2
  exit 1
fi

printf '%s\n' 'Disabling Spotlight Cmd+Space…'
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 \
  '{ enabled = 0; value = { parameters = (65535, 49, 1048576); type = standard; }; }'
killall SystemUIServer >/dev/null 2>&1 || true

if ! open -a "Alfred 5"; then
  printf '%s\n' 'Alfred 5 is not installed; set the shortcut manually after installing it.' >&2
  exit 0
fi

printf '%s\n' 'Opening Alfred preferences…'
script_file="$(mktemp "${TMPDIR:-/tmp}/set-alfred-hotkey.XXXXXX")"
cleanup() {
  rm -f "$script_file"
}
trap cleanup EXIT

cat >"$script_file" <<'APPLESCRIPT'
tell application "Alfred 5"
  activate
end tell

tell application "System Events"
  tell process "Alfred Preferences"
    delay 1
    if exists window 1 then
      keystroke "t" using {command down}
      delay 1
      keystroke " " using {command down}
      delay 1
      keystroke return
    end if
  end tell
end tell
APPLESCRIPT

if osascript "$script_file"; then
  printf '%s\n' 'Alfred automation completed; verify Cmd+Space manually.'
else
  printf '%s\n' 'Alfred automation needs Accessibility permission or manual setup.' >&2
fi

printf '%s\n' 'Manual path: Alfred Preferences → General → Alfred Hotkey → Cmd+Space.'
