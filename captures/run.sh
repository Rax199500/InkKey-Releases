#!/bin/bash
set -euo pipefail
root="$PWD"
work=$(mktemp -d)
cp -R InkKeyApple "$work/"
cd "$work/InkKeyApple"
python3 "$root/captures/prepare.py"
xcrun simctl list devices available -j > "$work/list.json"
id=$(python3 - "$work/list.json" <<'PY'
import json,sys
devices=json.load(open(sys.argv[1]))['devices']
phones=[d for k in sorted(devices,reverse=True) if 'iOS-' in k for d in devices[k] if d['name'].startswith('iPhone')]
print(next((d for d in phones if 'Pro Max' in d['name']),phones[0])['udid'])
PY
)
defaults write com.apple.iphonesimulator ConnectHardwareKeyboard -bool false
xcrun simctl boot "$id" || true
xcrun simctl bootstatus "$id" -b
xcodebuild -quiet -project InkKey.xcodeproj -scheme InkKey -configuration Debug -destination "platform=iOS Simulator,id=$id" -derivedDataPath "$work/build" CODE_SIGNING_ALLOWED=NO build
app="$work/build/Build/Products/Debug-iphonesimulator/InkKey.app"
bundle=$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")
xcrun simctl install "$id" "$app"
xcrun simctl ui "$id" appearance light
xcrun simctl status_bar "$id" override --time 9:41 --batteryState charged --batteryLevel 100 || true
mkdir -p "$root/screenshots"
i=0
for name in Main-Menu English-Keyboard Arabic-Keyboard Handwriting-Editor Keyboard-Themes Keyboard-Customization; do
 i=$((i+1))
 xcrun simctl launch --terminate-running-process "$id" "$bundle" -page "$i"
 sleep 5
 xcrun simctl io "$id" screenshot --type=png "$root/screenshots/0$i-$name.png"
 xcrun simctl terminate "$id" "$bundle"
done
cd "$root/screenshots"
test "$(shasum *.png | cut -d' ' -f1 | sort -u | wc -l)" -eq 6
sips -g pixelWidth -g pixelHeight *.png
