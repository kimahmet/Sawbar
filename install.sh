#!/usr/bin/env bash
# One-line installer: curl -fsSL https://raw.githubusercontent.com/kimahmet/Sawbar/main/install.sh | bash
set -euo pipefail

URL="https://github.com/kimahmet/Sawbar/releases/latest/download/Sawbar.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading Sawbar..."
curl -fsSL "$URL" -o "$TMP/Sawbar.zip"
ditto -x -k "$TMP/Sawbar.zip" "$TMP"
codesign --verify "$TMP/Sawbar.app" # refuse a damaged or tampered bundle

DEST=/Applications
[ -w "$DEST" ] || DEST="$HOME/Applications"
mkdir -p "$DEST"

pkill -x Sawbar 2>/dev/null || true
rm -rf "$DEST/Sawbar.app"
ditto "$TMP/Sawbar.app" "$DEST/Sawbar.app"
# The app is ad-hoc signed (not notarized), so clear the download flag Gatekeeper would block on.
xattr -dr com.apple.quarantine "$DEST/Sawbar.app" 2>/dev/null || true

open "$DEST/Sawbar.app"
echo "Installed to $DEST/Sawbar.app. Look for the gear icon in your menu bar."
