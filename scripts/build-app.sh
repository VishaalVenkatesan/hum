#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/build/Deck.app"

cd "$ROOT"
swift build -c release --arch arm64

BIN="$(swift build -c release --arch arm64 --show-bin-path)/Deck"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Deck"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

SIGNING_IDENTITY="Deck Local Signing"
if security find-identity -p codesigning | grep -q "$SIGNING_IDENTITY"; then
  codesign --force --deep --sign "$SIGNING_IDENTITY" "$APP"
else
  echo "Signing ad hoc. Run scripts/setup-signing.sh once so macOS keeps Deck's permissions across rebuilds."
  codesign --force --deep --sign - "$APP"
fi

echo "Built $APP"

if [[ "${1:-}" == "--zip" ]]; then
  rm -f "$ROOT/build/Deck.zip"
  ditto -c -k --keepParent "$APP" "$ROOT/build/Deck.zip"
  echo "Packaged $ROOT/build/Deck.zip"
fi

if [[ "${1:-}" == "--install" ]]; then
  pkill -x Deck || true
  rm -rf /Applications/Deck.app
  cp -R "$APP" /Applications/
  open /Applications/Deck.app
  echo "Installed to /Applications/Deck.app"
fi
