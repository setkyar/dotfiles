#!/usr/bin/env bash

# Set Control+1 through Control+9 as native macOS Spaces shortcuts.
set -Eeuo pipefail

if [[ "$(uname -s)" != Darwin ]]; then
  printf 'error: setup-desktop-shortcuts.sh supports macOS only.\n' >&2
  exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$SCRIPT_DIR/../backups"
DOMAIN="com.apple.symbolichotkeys"
PREFERENCES_FILE="$(mktemp "${TMPDIR:-/tmp}/symbolichotkeys.XXXXXX.plist")"
VERIFY_FILE="$(mktemp "${TMPDIR:-/tmp}/symbolichotkeys-verify.XXXXXX.plist")"

cleanup() {
  rm -f "$PREFERENCES_FILE" "$VERIFY_FILE"
}
trap cleanup EXIT

mkdir -p "$BACKUP_DIR"
backup="$BACKUP_DIR/symbolichotkeys-backup-$(date +%Y%m%d-%H%M%S).plist"
defaults export "$DOMAIN" "$backup" >/dev/null
defaults export "$DOMAIN" "$PREFERENCES_FILE" >/dev/null

# Use plistlib instead of `defaults ... -dict-add`. The latter stores values
# from its OpenStep dictionary argument as strings on current macOS releases;
# Symbolic Hot Keys requires a Boolean plus integer parameters.
/usr/bin/python3 - "$PREFERENCES_FILE" <<'PYTHON'
import plistlib
import sys

path = sys.argv[1]
keycodes = (18, 19, 20, 21, 23, 22, 26, 28, 25)

with open(path, "rb") as file:
    preferences = plistlib.load(file)

hotkeys = preferences.setdefault("AppleSymbolicHotKeys", {})
for desktop, keycode in enumerate(keycodes, start=1):
    hotkeys[str(117 + desktop)] = {
        "enabled": True,
        "value": {
            "parameters": [65535, keycode, 262144],
            "type": "standard",
        },
    }

with open(path, "wb") as file:
    plistlib.dump(preferences, file, fmt=plistlib.FMT_XML, sort_keys=False)
PYTHON

defaults import "$DOMAIN" "$PREFERENCES_FILE"

# Flush the preference cache and reload the two processes involved in Spaces.
killall cfprefsd >/dev/null 2>&1 || true
killall SystemUIServer >/dev/null 2>&1 || true
killall Dock >/dev/null 2>&1 || true
sleep 1

# Fail loudly unless macOS persisted all values using the required plist types.
defaults export "$DOMAIN" "$VERIFY_FILE" >/dev/null
/usr/bin/python3 - "$VERIFY_FILE" <<'PYTHON'
import plistlib
import sys

path = sys.argv[1]
keycodes = (18, 19, 20, 21, 23, 22, 26, 28, 25)

with open(path, "rb") as file:
    hotkeys = plistlib.load(file).get("AppleSymbolicHotKeys", {})

errors = []
for desktop, expected_keycode in enumerate(keycodes, start=1):
    hotkey_id = str(117 + desktop)
    entry = hotkeys.get(hotkey_id, {})
    parameters = entry.get("value", {}).get("parameters")
    expected = [65535, expected_keycode, 262144]
    if entry.get("enabled") is not True or parameters != expected:
        errors.append(
            f"Desktop {desktop}: enabled={entry.get('enabled')!r}, "
            f"parameters={parameters!r}, expected={expected!r}"
        )

if errors:
    raise SystemExit("Shortcut verification failed:\n" + "\n".join(errors))
PYTHON

count_main_spaces() {
  local spaces_file
  spaces_file="$(mktemp "${TMPDIR:-/tmp}/spaces-count.XXXXXX.plist")"
  defaults export com.apple.spaces "$spaces_file" >/dev/null
  /usr/bin/python3 - "$spaces_file" <<'PYTHON'
import plistlib
import sys

with open(sys.argv[1], "rb") as file:
    preferences = plistlib.load(file)

monitors = (
    preferences.get("SpacesDisplayConfiguration", {})
    .get("Management Data", {})
    .get("Monitors", [])
)
main = next(
    (monitor for monitor in monitors if monitor.get("Display Identifier") == "Main"),
    None,
)
print(sum(space.get("type") == 0 for space in (main or {}).get("Spaces", [])))
PYTHON
  rm -f "$spaces_file"
}

# Native shortcuts only work when their target Spaces exist. Create missing
# Spaces on the main display, but leave an existing set of nine unchanged.
space_count="$(count_main_spaces)"
while ((space_count < 9)); do
  "$SCRIPT_DIR/add-new-desktop.sh"
  sleep 0.5
  new_space_count="$(count_main_spaces)"
  if ((new_space_count <= space_count)); then
    printf 'error: expected a new Space, but the main display still has %s.\n' "$space_count" >&2
    exit 1
  fi
  space_count="$new_space_count"
done

# Close Mission Control if the script opened it.
osascript -e 'tell application "System Events" to key code 53' >/dev/null 2>&1 || true

# Register the shortcuts again now that every target Space exists. Dock only
# registers switch-to-Desktop shortcuts for Spaces present when it starts.
defaults import "$DOMAIN" "$PREFERENCES_FILE"
killall cfprefsd >/dev/null 2>&1 || true
killall SystemUIServer >/dev/null 2>&1 || true
killall Dock >/dev/null 2>&1 || true
sleep 1

HAMMERSPOON_APP="/Applications/Hammerspoon.app"
HAMMERSPOON_CONFIG="$HOME/.hammerspoon/init.lua"
if [[ ! -d "$HAMMERSPOON_APP" ]]; then
  printf '%s\n' 'error: Hammerspoon is not installed. Run `brew install --cask hammerspoon`.' >&2
  exit 1
fi
if [[ ! -r "$HAMMERSPOON_CONFIG" ]]; then
  printf '%s\n' 'error: ~/.hammerspoon/init.lua is missing. Run ./symlink.sh first.' >&2
  exit 1
fi

open -gja Hammerspoon
for _ in {1..50}; do
  pgrep -x Hammerspoon >/dev/null 2>&1 && break
  sleep 0.1
done

# Wait for the managed config to load its IPC module.
for _ in {1..50}; do
  hs -c 'return "ready"' >/dev/null 2>&1 && break
  sleep 0.1
done
if ! hs -c 'return "ready"' >/dev/null 2>&1; then
  printf '%s\n' 'error: Hammerspoon did not load the managed configuration.' >&2
  exit 1
fi

# Ask macOS for Accessibility permission on first setup. Apple does not permit
# command-line tools to approve this security-sensitive permission themselves.
accessibility_state="$(hs -c 'return tostring(hs.accessibilityState(true))' 2>/dev/null | tail -n 1 || printf false)"
if [[ "$accessibility_state" != true ]]; then
  open 'x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility'
  printf '%s\n' 'error: enable Hammerspoon in Accessibility, then rerun this script.' >&2
  exit 1
fi

# Reloading invalidates the CLI message port that requested the reload, so its
# transport error is expected. Wait for the new IPC endpoint before verifying.
hs -c 'hs.reload()' >/dev/null 2>&1 || true
for _ in {1..50}; do
  hs -c 'return "ready"' >/dev/null 2>&1 && break
  sleep 0.1
done
loaded_space_count="$(hs -c 'return tostring(dotfilesDesktopCount())' 2>/dev/null | tail -n 1 || true)"
if [[ "$loaded_space_count" != "$space_count" ]]; then
  printf 'error: Hammerspoon loaded %s Spaces; expected %s.\n' \
    "${loaded_space_count:-none}" "$space_count" >&2
  exit 1
fi

printf '%s\n' 'Configured and verified Control+1 through Control+9 for macOS Spaces.'
printf 'Hammerspoon desktop bindings: active\n'
printf 'Main display Spaces: %s\n' "$space_count"
printf 'Backup: %s\n' "$backup"
