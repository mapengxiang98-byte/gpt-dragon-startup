#!/bin/bash
set -euo pipefail
[[ $(uname -s) == Darwin ]] || { echo 'This uninstaller requires macOS.' >&2; exit 1; }
LABEL=io.github.mapengxiang98-byte.gpt-dragon-startup
for NAME in GPTDragonStartup ChatGPTDragonLauncher; do
  DEST="$HOME/Applications/$NAME.app"
  if [[ -e "$DEST" && ! -f "$DEST/Contents/Resources/.gpt-dragon-managed" ]]; then echo "Unmanaged app: $DEST" >&2; exit 1; fi
done
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
pkill -f '/GPTDragonStartup[.]app/Contents/MacOS/GPTDragonStartup' 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
for NAME in GPTDragonStartup ChatGPTDragonLauncher; do rm -rf "$HOME/Applications/$NAME.app"; done
rm -rf "$HOME/Library/Application Support/GPTDragonStartup"
rm -f "$HOME/Library/Logs/GPTDragonStartup.log"
defaults delete "$LABEL" 2>/dev/null || true
defaults delete io.github.mapengxiang98-byte.gpt-dragon-launcher 2>/dev/null || true
echo 'Removed GPT Dragon Startup. ChatGPT and old backup apps were not removed.'
