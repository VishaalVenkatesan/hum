#!/bin/bash
set -euo pipefail

REPO="VishaalVenkatesan/hum"
URL="https://github.com/$REPO/releases/latest/download/Deck.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [[ "$(uname -m)" != "arm64" ]]; then
  echo "Deck requires a Mac with Apple Silicon." >&2
  exit 1
fi

if [[ "$(sw_vers -productVersion | cut -d. -f1)" -lt 14 ]]; then
  echo "Deck requires macOS 14 Sonoma or later." >&2
  exit 1
fi

echo "Downloading Deck..."
curl -fsSL "$URL" -o "$TMP/Deck.zip"
ditto -x -k "$TMP/Deck.zip" "$TMP"

pkill -x Deck 2>/dev/null || true
while pgrep -x Deck >/dev/null; do sleep 0.2; done
rm -rf /Applications/Deck.app
mv "$TMP/Deck.app" /Applications/
xattr -dr com.apple.quarantine /Applications/Deck.app 2>/dev/null || true

open /Applications/Deck.app
echo "Deck is installed in /Applications and running in your menu bar."
