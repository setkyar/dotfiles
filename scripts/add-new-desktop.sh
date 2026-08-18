#!/usr/bin/env bash

# Add one Space to the main macOS display through Mission Control.
# The terminal application running this script needs Accessibility permission.
set -Eeuo pipefail

if [[ "$(uname -s)" != Darwin ]]; then
  printf 'error: add-new-desktop.sh supports macOS only.\n' >&2
  exit 1
fi

mission_control_open() {
  osascript -e \
    'tell application "System Events" to tell process "Dock" to exists group "Mission Control"' \
    2>/dev/null | grep -q '^true$'
}

if ! mission_control_open; then
  open -a "Mission Control"
  for _ in {1..50}; do
    mission_control_open && break
    sleep 0.1
  done
fi

if ! mission_control_open; then
  printf '%s\n' \
    'Mission Control did not open. Grant Accessibility access to your terminal and try again.' >&2
  exit 1
fi

if ! osascript <<'APPLESCRIPT' >/dev/null
 tell application "System Events"
  tell process "Dock"
    tell group "Mission Control"
      tell group 1
        tell group "Spaces Bar"
          click (first button whose description is "add desktop")
        end tell
      end tell
    end tell
  end tell
end tell
APPLESCRIPT
then
  printf '%s\n' \
    'Could not add a Space. Grant Accessibility access to your terminal and try again.' >&2
  exit 1
fi
