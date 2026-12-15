#!/bin/sh
set -eu
cd "$(dirname "$0")"
plutil -lint InkKey.plist Keys.plist InkKey.xcodeproj/project.pbxproj
xcodebuild -project InkKey.xcodeproj -scheme InkKey -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData CODE_SIGNING_ALLOWED=NO build
test -f DerivedData/Build/Products/Debug-iphonesimulator/InkKey.app/PlugIns/Keys.appex/Keys
