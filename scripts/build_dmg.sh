#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/dist/build"
APP_DIR="$BUILD_DIR/MirrorOn.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
STAGING_DIR="$ROOT_DIR/dist/staging"
DMG_PATH="$ROOT_DIR/dist/MirrorOn.dmg"

rm -rf "$BUILD_DIR" "$STAGING_DIR"
mkdir -p "$MACOS_DIR" "$CONTENTS_DIR/Resources" "$STAGING_DIR"

swift build --package-path "$ROOT_DIR" -c release

cp "$ROOT_DIR/.build/release/MirrorOn" "$MACOS_DIR/MirrorOn"
cp "$ROOT_DIR/Support/Info.plist" "$CONTENTS_DIR/Info.plist"
chmod +x "$MACOS_DIR/MirrorOn"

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
