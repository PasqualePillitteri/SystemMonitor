#!/bin/sh
# Build universale e DMG in dist/
# Con TEAM_ID l'app viene firmata e notarizzata tramite l'account collegato a Xcode, altrimenti firma ad-hoc
set -eu
cd "$(dirname "$0")/.."

team=${TEAM_ID:-}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

archive="$work/SystemMonitor.xcarchive"
xcodebuild -project SystemMonitor.xcodeproj -scheme SystemMonitor -configuration Release \
  -destination 'generic/platform=macOS' -archivePath "$archive" \
  ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO \
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO archive -quiet
app="$archive/Products/Applications/SystemMonitor.app"

if [ -n "$team" ]; then
  options="$work/export.plist"
  plutil -create xml1 "$options"
  plutil -insert method -string developer-id "$options"
  plutil -insert destination -string upload "$options"
  plutil -insert signingStyle -string automatic "$options"
  plutil -insert teamID -string "$team" "$options"
  xcodebuild -exportArchive -archivePath "$archive" -exportOptionsPlist "$options" \
    -exportPath "$work/upload" -allowProvisioningUpdates -quiet

  # Apple di solito risponde in pochi minuti
  tries=0
  until xcodebuild -exportNotarizedApp -archivePath "$archive" -exportPath "$work/notarized" >"$work/log" 2>&1; do
    tries=$((tries + 1))
    [ "$tries" -lt 40 ] || { cat "$work/log" >&2; exit 1; }
    sleep 15
  done
  app="$work/notarized/SystemMonitor.app"
  xcrun stapler validate -q "$app"
  spctl --assess --type execute --verbose "$app"
fi

codesign --verify --strict "$app"
version=$(defaults read "$app/Contents/Info" CFBundleShortVersionString)

mkdir -p "$work/stage" dist
ditto "$app" "$work/stage/SystemMonitor.app"
ln -s /Applications "$work/stage/Applications"
hdiutil create -volname "System Monitor" -srcfolder "$work/stage" -ov -format UDZO "dist/SystemMonitor-$version.dmg"
