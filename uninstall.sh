#!/usr/bin/env bash
# elevenlabs-ptt uninstaller.
# Removes all installed files. Leaves the config (with your API key) untouched.
set -euo pipefail

APP_DIR="$HOME/.local/share/elevenlabs-ptt"
BIN_FILE="$HOME/.local/bin/elevenlabs-ptt"
CONFIG_DIR="$HOME/.config/elevenlabs-stt"
SYSTEMD_FILE="$HOME/.config/systemd/user/elevenlabs-ptt.service"

bold() { printf "\033[1m%s\033[0m\n" "$*"; }

bold "==> Stopping systemd user service (if present)"
systemctl --user disable --now elevenlabs-ptt.service 2>/dev/null || true

bold "==> Removing files"
rm -rf "$APP_DIR"
rm -f "$BIN_FILE"
rm -f "$SYSTEMD_FILE"
systemctl --user daemon-reload || true

bold "==> Done."
echo
if [[ -d "$CONFIG_DIR" ]]; then
    echo "Config directory left in place (may contain your API key):"
    echo "  $CONFIG_DIR"
    echo "Remove manually if you want a complete wipe:"
    echo "  rm -rf $CONFIG_DIR"
fi
