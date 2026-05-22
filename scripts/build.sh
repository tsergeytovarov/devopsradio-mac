#!/usr/bin/env bash
set -euo pipefail

xcodegen generate
xcodebuild \
    -project DevOpsRadio.xcodeproj \
    -scheme DevOpsRadio \
    -configuration Release \
    -derivedDataPath build \
    CODE_SIGN_IDENTITY=- \
    CODE_SIGNING_REQUIRED=NO \
    ONLY_ACTIVE_ARCH=NO \
    build

echo "Built: build/Build/Products/Release/DevOpsRadio.app"
