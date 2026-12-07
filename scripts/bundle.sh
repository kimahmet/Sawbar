#!/usr/bin/env bash
# Builds build/Sawbar.app (release, ad-hoc signed). No signing identity or team ID is stored in the repo.
set -euo pipefail
cd "$(dirname "$0")/.."

ARCHS=(--arch arm64 --arch x86_64) # universal binary
swift build -c release "${ARCHS[@]}"
APP=build/Sawbar.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp "$(swift build -c release "${ARCHS[@]}" --show-bin-path)/Sawbar" "$APP/Contents/MacOS/Sawbar"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Sawbar</string>
  <key>CFBundleIdentifier</key><string>${BUNDLE_ID:-io.github.sawbar}</string>
  <key>CFBundleExecutable</key><string>Sawbar</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>${VERSION:-0.2.0}</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>26.0</string>
  <key>LSUIElement</key><true/>
  <key>LSApplicationCategoryType</key><string>public.app-category.casual-games</string>
</dict></plist>
PLIST

# Ad-hoc sign with hardened runtime. For distribution, sign with your own Developer ID locally (never commit it).
codesign --force --options runtime --sign - "$APP"
rm -f build/Sawbar.zip
ditto -c -k --keepParent "$APP" build/Sawbar.zip
echo "Built $APP and build/Sawbar.zip"
