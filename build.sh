#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "Building ToolBox..."
swift build -c debug

APP_DIR=".build/ToolBox.app"
CONTENTS="$APP_DIR/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

rm -rf "$APP_DIR"
mkdir -p "$MACOS" "$RESOURCES"

cp .build/debug/ToolBox "$MACOS/ToolBox"
cp Resources/Info.plist "$CONTENTS/Info.plist"

echo "APPL????" > "$CONTENTS/PkgInfo"

# Generate .icns from PNGs
ICONSET="$RESOURCES/AppIcon.iconset"
mkdir -p "$ICONSET"
ICON_SRC="Resources/Assets.xcassets/AppIcon.appiconset"
cp "$ICON_SRC/icon_16.png"   "$ICONSET/icon_16x16.png"
cp "$ICON_SRC/icon_32.png"   "$ICONSET/icon_16x16@2x.png"
cp "$ICON_SRC/icon_32.png"   "$ICONSET/icon_32x32.png"
cp "$ICON_SRC/icon_64.png"   "$ICONSET/icon_32x32@2x.png"
cp "$ICON_SRC/icon_128.png"  "$ICONSET/icon_128x128.png"
cp "$ICON_SRC/icon_256.png"  "$ICONSET/icon_128x128@2x.png"
cp "$ICON_SRC/icon_256.png"  "$ICONSET/icon_256x256.png"
cp "$ICON_SRC/icon_512.png"  "$ICONSET/icon_256x256@2x.png"
cp "$ICON_SRC/icon_512.png"  "$ICONSET/icon_512x512.png"
cp "$ICON_SRC/icon_1024.png" "$ICONSET/icon_512x512@2x.png"
iconutil -c icns "$ICONSET" -o "$RESOURCES/AppIcon.icns"
rm -rf "$ICONSET"

echo "Build complete: $APP_DIR"
echo "Run with: open $APP_DIR"
