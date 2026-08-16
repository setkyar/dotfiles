#!/usr/bin/env bash

# Set Control+1 through Control+9 as macOS Spaces shortcuts.
set -Eeuo pipefail

if [[ "$(uname -s)" != Darwin ]]; then
  printf 'error: setup-desktop-shortcuts.sh supports macOS only.\n' >&2
  exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$SCRIPT_DIR/../backups"
DOMAIN="com.apple.symbolichotkeys"

mkdir -p "$BACKUP_DIR"
backup="$BACKUP_DIR/symbolichotkeys-backup-$(date +%Y%m%d-%H%M%S).plist"
defaults export "$DOMAIN" "$backup" >/dev/null

# macOS ANSI number-row virtual keycodes are not sequential after 4.
KEYCODES=(18 19 20 21 23 22 26 28 25)
for index in "${!KEYCODES[@]}"; do
  desktop=$((index + 1))
  hotkey_id=$((117 + desktop))
  keycode="${KEYCODES[$index]}"
  defaults write "$DOMAIN" AppleSymbolicHotKeys -dict-add "$hotkey_id" \
    "{enabled = 1; value = {parameters = (65535, $keycode, 262144); type = standard; };}"
done

killall SystemUIServer >/dev/null 2>&1 || true
killall Dock >/dev/null 2>&1 || true

printf '%s\n' 'Configured Control+1 through Control+9 for Desktop 1 through Desktop 9.'
printf 'Backup: %s\n' "$backup"
