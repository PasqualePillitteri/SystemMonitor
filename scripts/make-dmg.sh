#!/bin/sh
# Build universale e DMG in dist/
set -eu
cd "$(dirname "$0")/.."

derived=$(mktemp -d)
stage=$(mktemp -d)
trap 'rm -rf "$derived" "$stage"' EXIT

xcodebuild -project SystemMonitor.xcodeproj -scheme SystemMonitor -configuration Release \
  -derivedDataPath "$derived" ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO \
  CODE_SIGN_IDENTITY=- clean build -quiet

app="$derived/Build/Products/Release/SystemMonitor.app"
version=$(defaults read "$app/Contents/Info" CFBundleShortVersionString)

cp -R "$app" "$stage/"
ln -s /Applications "$stage/Applications"

mkdir -p dist
hdiutil create -volname "System Monitor" -srcfolder "$stage" -ov -format UDZO "dist/SystemMonitor-$version.dmg"
