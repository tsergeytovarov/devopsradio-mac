#!/usr/bin/env bash
set -euo pipefail

APP="build/Build/Products/Release/DevOpsRadio.app"
test -d "$APP"

codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"
echo "Ad-hoc signed: $APP"
