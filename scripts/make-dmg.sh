#!/bin/sh
# Build universale e DMG in dist/
# Con TEAM_ID e NOTARY_PROFILE firma con Developer ID e notarizza, altrimenti firma ad-hoc
set -eu
cd "$(dirname "$0")/.."

team=${TEAM_ID:-}
profile=${NOTARY_PROFILE:-}
identity=-

if [ -n "$team" ]; then
  [ -n "$profile" ] || { echo "NOTARY_PROFILE is missing" >&2; exit 1; }
  # L'hash evita ambiguità se nel portachiavi ci sono più certificati
  identity=$(security find-identity -v -p codesigning | awk -v team="($team)" '/Developer ID Application/ && index($0, team) { print $2; exit }')
  [ -n "$identity" ] || { echo "No Developer ID Application certificate for team $team" >&2; exit 1; }
  xcrun notarytool history --keychain-profile "$profile" >/dev/null
fi

derived=$(mktemp -d)
stage=$(mktemp -d)
trap 'rm -rf "$derived" "$stage"' EXIT

set -- CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="$identity" CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO
if [ -n "$team" ]; then
  set -- "$@" DEVELOPMENT_TEAM="$team" OTHER_CODE_SIGN_FLAGS=--timestamp
fi

xcodebuild -project SystemMonitor.xcodeproj -scheme SystemMonitor -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath "$derived" \
  ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO "$@" clean build -quiet

app="$derived/Build/Products/Release/SystemMonitor.app"
codesign --verify --strict "$app"
version=$(defaults read "$app/Contents/Info" CFBundleShortVersionString)
dmg="dist/SystemMonitor-$version.dmg"

cp -R "$app" "$stage/"
ln -s /Applications "$stage/Applications"

mkdir -p dist
hdiutil create -volname "System Monitor" -srcfolder "$stage" -ov -format UDZO "$dmg"

if [ -n "$team" ]; then
  codesign --sign "$identity" --timestamp "$dmg"
  xcrun notarytool submit "$dmg" --keychain-profile "$profile" --wait
  xcrun stapler staple "$dmg"
  spctl --assess --type open --context context:primary-signature --verbose "$dmg"
fi
