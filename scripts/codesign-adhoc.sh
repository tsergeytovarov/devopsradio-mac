#!/usr/bin/env bash
set -euo pipefail

APP="build/Build/Products/Release/DevOpsRadio.app"
WIDGET="$APP/Contents/PlugIns/DevOpsRadioWidget.appex"
HOST_ENTITLEMENTS="App/Resources/DevOpsRadio.entitlements"
WIDGET_ENTITLEMENTS="Widget/DevOpsRadioWidget.entitlements"

test -d "$APP" || { echo "Missing $APP — run scripts/build.sh first"; exit 1; }

# Sign INSIDE-OUT — nested bundles first with their own entitlements,
# then the outer bundle. `--deep` is NOT used because it strips entitlements
# from nested PlugIns (which would make widget extensions invalid).

if [[ -d "$WIDGET" ]]; then
    codesign --force --sign - --entitlements "$WIDGET_ENTITLEMENTS" "$WIDGET"
fi

codesign --force --sign - --entitlements "$HOST_ENTITLEMENTS" "$APP"

# Verify the whole bundle including nested signatures.
codesign --verify --deep --strict "$APP"

echo "Ad-hoc signed: $APP"
