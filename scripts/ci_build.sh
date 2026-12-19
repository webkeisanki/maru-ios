#!/usr/bin/env bash
# Full CI pipeline: build the unsigned IPA on a macOS runner and
# publish it (plus icon and AltStore source.json) to the "latest"
# release. Kept in the repo so the workflow file stays tiny.
# Expects GH_TOKEN in the environment for the gh CLI.
set -euo pipefail

xcodebuild -version
sw_vers

brew install xcodegen

python3 scripts/prepare_assets.py
xcodegen generate

xcodebuild \
  -project Maru.xcodeproj \
  -scheme Maru \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_IDENTITY="" \
  build | tail -n 80

APP=$(find build/Build/Products -maxdepth 2 -name 'Maru.app' | head -1)
echo "app: $APP"
test -n "$APP"
echo "--- bundle contents ---"
find "$APP" -maxdepth 2 | sort
echo "--- widget extension must exist ---"
test -d "$APP/PlugIns/MaruWidgets.appex"
/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Info.plist"
/usr/libexec/PlistBuddy -c 'Print :NSSupportsLiveActivities' "$APP/Info.plist"
/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/PlugIns/MaruWidgets.appex/Info.plist"

rm -rf Payload Maru.ipa
mkdir Payload
cp -R "$APP" Payload/
zip -qry Maru.ipa Payload
ls -l Maru.ipa

python3 scripts/make_source.py

gh release view latest >/dev/null 2>&1 || gh release create latest --title "マル latest" --notes "Unsigned IPA for AltStore. Keep app extensions when installing."
gh release upload latest Maru.ipa icon.png source.json --clobber
gh release view latest --json assets --jq '.assets[] | "\(.name) \(.size) \(.url)"'
