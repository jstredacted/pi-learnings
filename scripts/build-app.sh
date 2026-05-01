#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP_NAME="PiLearnings"
DISPLAY_NAME="Pi Learnings"
BUILD_DIR="$ROOT/build"
APP_DIR="$BUILD_DIR/$DISPLAY_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

swift build -c release

rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

cp "$ROOT/.build/release/$APP_NAME" "$MACOS_DIR/$APP_NAME"
chmod +x "$MACOS_DIR/$APP_NAME"
cp "$ROOT/Resources/Info.plist" "$CONTENTS_DIR/Info.plist"
if [ -f "$ROOT/Resources/AppIcon.icns" ]; then
  cp "$ROOT/Resources/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
fi
if [ -f "$ROOT/Resources/AppIcon.png" ]; then
  cp "$ROOT/Resources/AppIcon.png" "$RESOURCES_DIR/AppIcon.png"
fi
if [ -d "$ROOT/Resources/Sounds" ]; then
  mkdir -p "$RESOURCES_DIR/Sounds"
  cp "$ROOT/Resources/Sounds"/* "$RESOURCES_DIR/Sounds/"
fi

codesign --force --deep --sign - "$APP_DIR"

echo "Built app bundle: $APP_DIR"
