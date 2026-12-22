#!/bin/bash
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
OUT=${1:-"$HERE/build"}
[[ $(uname -s) == Darwin ]] || { echo 'Requires macOS 13+ and Xcode Command Line Tools.' >&2; exit 1; }
xcrun --find swiftc >/dev/null
for f in intro.mp4 loop.mp4 intro-last.png; do [[ -f "$ROOT/assets/$f" ]] || exit 1; done
mkdir -p "$OUT"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/gpt-dragon-build.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
for NAME in GPTDragonStartup ChatGPTDragonLauncher; do
  APP="$WORK/$NAME.app"
  mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
  if [[ $NAME == GPTDragonStartup ]]; then SRC=main.swift; ID=io.github.mapengxiang98-byte.gpt-dragon-startup; else SRC=Launcher.swift; ID=io.github.mapengxiang98-byte.gpt-dragon-launcher; fi
  SOURCES=("$HERE/Sources/$SRC")
  if [[ $NAME == GPTDragonStartup ]]; then SOURCES+=("$HERE/Sources/CoverLayout.swift"); fi
  for ARCH in arm64 x86_64; do
    xcrun swiftc -swift-version 5 -O -target "$ARCH-apple-macos13.0" -o "$WORK/$NAME-$ARCH" "${SOURCES[@]}" -framework AppKit -framework AVFoundation
  done
  xcrun lipo -create "$WORK/$NAME-arm64" "$WORK/$NAME-x86_64" -output "$APP/Contents/MacOS/$NAME"
  cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>$ID</string>
<key>CFBundleName</key><string>$NAME</string>
<key>CFBundleExecutable</key><string>$NAME</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.2.1</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
  printf '%s\n' 'GPTDragonStartup-managed-v1' > "$APP/Contents/Resources/.gpt-dragon-managed"
  if [[ $NAME == GPTDragonStartup ]]; then
    cp "$ROOT/assets/intro.mp4" "$ROOT/assets/loop.mp4" "$ROOT/assets/intro-last.png" "$APP/Contents/Resources/"
    cp "$ROOT/NOTICE.md" "$HERE/uninstall.sh" "$APP/Contents/Resources/"
    cp -R "$ROOT/third-party" "$APP/Contents/Resources/"
  fi
  /usr/bin/codesign --force --sign - "$APP"
  /usr/bin/codesign --verify --strict "$APP"
  [[ ! -e "$OUT/$NAME.app" ]] || { echo "Output exists: $OUT/$NAME.app" >&2; exit 1; }
  /usr/bin/ditto "$APP" "$OUT/$NAME.app"
done
echo "Built universal macOS apps in $OUT"
