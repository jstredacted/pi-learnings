#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_SRC="$ROOT/build/Pi Learnings.app"
APP_DST_DIR="/Users/justin/Applications"
APP_DST="$APP_DST_DIR/Pi Learnings.app"

if [ ! -d "$APP_SRC" ]; then
  "$ROOT/scripts/build-app.sh"
fi

mkdir -p "$APP_DST_DIR"
rm -rf "$APP_DST"
ditto "$APP_SRC" "$APP_DST"
codesign --force --deep --sign - "$APP_DST"

echo "Installed app bundle: $APP_DST"
