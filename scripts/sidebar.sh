#!/usr/bin/env bash

# Add existing folders to the Finder sidebar using the Finder shortcut.
set -Eeuo pipefail

if [[ "$(uname -s)" != Darwin ]]; then
  printf 'error: sidebar.sh supports macOS only.\n' >&2
  exit 1
fi

SIDEBAR_DIRS=(
  "$HOME/explore-code"
  "$HOME/work"
  "$HOME/school"
)

for directory in "${SIDEBAR_DIRS[@]}"; do
  if [[ ! -d "$directory" ]]; then
    printf 'skipping missing directory: %s\n' "$directory"
    continue
  fi

  printf 'Adding %s to the Finder sidebar…\n' "$directory"
  if ! osascript - "$directory" <<'APPLESCRIPT'
on run argv
  set directoryPath to item 1 of argv
  tell application "Finder"
    activate
    set targetFolder to POSIX file directoryPath as alias
    select targetFolder
  end tell

  tell application "System Events"
    tell process "Finder"
      delay 1
      keystroke "t" using {control down, command down}
    end tell
  end tell
end run
APPLESCRIPT
  then
    printf 'warning: could not add %s; check Finder Accessibility permission.\n' "$directory" >&2
  fi
done

printf '%s\n' 'Done. Restart Finder with `killall Finder` if the sidebar has not refreshed.'
