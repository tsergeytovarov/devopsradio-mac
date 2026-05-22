.PHONY: gen build run clean test

gen:
	xcodegen generate

build: gen
	xcodebuild -project DevOpsRadio.xcodeproj -scheme DevOpsRadio -configuration Debug -derivedDataPath build CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO ONLY_ACTIVE_ARCH=YES build

run: build
	open build/Build/Products/Debug/DevOpsRadio.app

test: gen
	xcodebuild -project DevOpsRadio.xcodeproj -scheme DevOpsRadio -configuration Debug -derivedDataPath build CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO test

clean:
	rm -rf build dist DevOpsRadio.xcodeproj
