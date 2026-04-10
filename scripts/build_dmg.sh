#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ARCHIVE_DIR="$ROOT_DIR/dist/archive"
BUILD_DIR="$ROOT_DIR/dist/build"
APP_DIR="$BUILD_DIR/MirrorOn.app"
STAGING_DIR="$ROOT_DIR/dist/staging"
DMG_PATH="$ROOT_DIR/dist/MirrorOn.dmg"

rm -rf "$BUILD_DIR" "$STAGING_DIR" "$ARCHIVE_DIR"
mkdir -p "$BUILD_DIR" "$STAGING_DIR"

xcodebuild \
  -project "$ROOT_DIR/MirrorOn.xcodeproj" \
  -scheme "MirrorOn" \
  -configuration Release \
  -derivedDataPath "$ARCHIVE_DIR" \
  build

cp -R "$ARCHIVE_DIR/Build/Products/Release/MirrorOn.app" "$APP_DIR"
codesign --force --deep --sign - "$APP_DIR"

cp -R "$APP_DIR" "$STAGING_DIR/"
ln -s /Applications "$STAGING_DIR/Applications"

rm -f "$DMG_PATH"
hdiutil create \
  -volname "MirrorOn" \
  -srcfolder "$STAGING_DIR" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

echo "Created $DMG_PATH"
