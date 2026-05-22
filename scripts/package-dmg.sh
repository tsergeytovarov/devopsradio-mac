#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:-dev}"
APP="build/Build/Products/Release/DevOpsRadio.app"
OUT_DIR="dist"
mkdir -p "$OUT_DIR"

create-dmg \
    --volname "DevOpsRadio" \
    --window-size 540 380 \
    --icon-size 96 \
    --icon "DevOpsRadio.app" 140 180 \
    --app-drop-link 400 180 \
    "$OUT_DIR/DevOpsRadio-${VERSION}.dmg" \
    "$APP"

echo "Packaged: $OUT_DIR/DevOpsRadio-${VERSION}.dmg"
