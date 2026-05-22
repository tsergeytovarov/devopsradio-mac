.PHONY: gen build run clean test release

gen:
	xcodegen generate

build: gen
	xcodebuild -project DevOpsRadio.xcodeproj -scheme DevOpsRadio -configuration Debug -derivedDataPath build CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO ONLY_ACTIVE_ARCH=YES build

run: build
	open build/Build/Products/Debug/DevOpsRadio.app

test: gen
	xcodebuild -project DevOpsRadio.xcodeproj -scheme DevOpsRadio -configuration Debug -derivedDataPath build CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO test

release:
	./scripts/build.sh
	./scripts/codesign-adhoc.sh
	./scripts/package-dmg.sh dev

clean:
	rm -rf build dist DevOpsRadio.xcodeproj
