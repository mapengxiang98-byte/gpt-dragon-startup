#!/bin/bash
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
AUTO_START=true
[[ ${1:-} != --no-autostart ]] || AUTO_START=false
[[ $(uname -s) == Darwin ]] || { echo 'This installer requires macOS.' >&2; exit 1; }
MAJOR=$(sw_vers -productVersion | cut -d. -f1)
(( MAJOR >= 13 )) || { echo 'macOS 13+ is required.' >&2; exit 1; }
if pgrep -f '/GPTBootAnimation[.]app/Contents/MacOS/GPTBootAnimation' >/dev/null; then
  echo 'Exit the original GPT boot-animation helper before installing.' >&2; exit 1
fi
LABEL=io.github.mapengxiang98-byte.gpt-dragon-startup
APPS="$HOME/Applications"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
for NAME in GPTDragonStartup ChatGPTDragonLauncher; do
  if [[ -e "$APPS/$NAME.app" && ! -f "$APPS/$NAME.app/Contents/Resources/.gpt-dragon-managed" ]]; then
    echo "Unmanaged destination exists: $APPS/$NAME.app" >&2; exit 1
  fi
done
WORK=$(mktemp -d "${TMPDIR:-/tmp}/gpt-dragon-install.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
if [[ -d "$HERE/GPTDragonStartup.app" && -d "$HERE/ChatGPTDragonLauncher.app" ]]; then SRC="$HERE"; else
  /bin/bash "$HERE/build.sh" "$WORK/built"
  SRC="$WORK/built"
fi
for NAME in GPTDragonStartup ChatGPTDragonLauncher; do /usr/bin/codesign --verify --strict "$SRC/$NAME.app"; done
mkdir -p "$APPS" "$HOME/Library/LaunchAgents"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
pkill -f '/GPTDragonStartup[.]app/Contents/MacOS/GPTDragonStartup' 2>/dev/null || true
STAMP=$(date +%Y%m%d-%H%M%S)
for NAME in GPTDragonStartup ChatGPTDragonLauncher; do
  DEST="$APPS/$NAME.app"
  [[ ! -e "$DEST" ]] || mv "$DEST" "$DEST.backup-$STAMP"
  /usr/bin/ditto "$SRC/$NAME.app" "$DEST"
done
rm -f "$PLIST"
if $AUTO_START; then
  EXEC="$APPS/ChatGPTDragonLauncher.app/Contents/MacOS/ChatGPTDragonLauncher"
  XML_EXEC=$(printf '%s' "$EXEC" | sed -e 's/\&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g')
  cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$LABEL</string>
<key>ProgramArguments</key><array><string>$XML_EXEC</string></array>
<key>RunAtLoad</key><true/>
</dict></plist>
PLIST
  plutil -lint "$PLIST"
  launchctl bootstrap "gui/$(id -u)" "$PLIST"
else
  open "$APPS/ChatGPTDragonLauncher.app"
fi
echo 'Installed. Use ChatGPTDragonLauncher to launch ChatGPT with the animation.'
echo 'The animation helper exits when ChatGPT quits. No persistent launcher remains.'
