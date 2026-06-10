#!/bin/bash
# Builds LiveWallpaper.app from the Swift sources — no Xcode project needed.
set -euo pipefail

cd "$(dirname "$0")"

APP="LiveWallpaper.app"
EXEC="LiveWallpaper"

echo "==> Cleaning previous build"
rm -rf "$APP"

echo "==> Creating app bundle"
mkdir -p "$APP/Contents/MacOS"
mkdir -p "$APP/Contents/Resources"
cp Info.plist "$APP/Contents/Info.plist"

echo "==> Compiling Swift sources"
swiftc -O \
    -o "$APP/Contents/MacOS/$EXEC" \
    Sources/*.swift \
    -framework Cocoa \
    -framework AVFoundation \
    -framework AVKit \
    -framework QuartzCore

echo "==> Ad-hoc code signing"
codesign --force --deep --sign - "$APP"

echo "==> Done: $(pwd)/$APP"
echo "    Launch with:  open $APP"
