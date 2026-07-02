#!/bin/bash
# Assembles VoiceDictation.app from a release SwiftPM build and ad-hoc signs it.
#
# There's no Xcode installed (only Command Line Tools), so `xcodebuild` isn't available —
# this hand-assembles the .app bundle that `swift build` alone doesn't produce.
# Ad-hoc signing (not notarization) is enough to get mic/Accessibility prompts to fire at all
# for a personal, unshipped tool — but TCC keys grants off the build's content hash, which
# changes on every rebuild, so expect to re-grant permissions after each run of this script.
# See README.md for the self-signed-cert alternative if that gets annoying.
set -euo pipefail

cd "$(dirname "$0")/.."

APP_NAME="VoiceDictation"
BUNDLE_ID="com.anuragsahay.VoiceDictation"
BUILD_DIR=".build/release"
APP_DIR="$BUILD_DIR/$APP_NAME.app"

echo "Building release binary..."
swift build -c release

echo "Assembling $APP_NAME.app..."
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

cp "$BUILD_DIR/$APP_NAME" "$APP_DIR/Contents/MacOS/$APP_NAME"
cp Resources/Info.plist "$APP_DIR/Contents/Info.plist"

# Copy any SwiftPM resource bundles (e.g. KeyboardShortcuts' localization bundle) alongside
# the binary so Bundle.module lookups still resolve inside the packaged .app.
for bundle in "$BUILD_DIR"/*.bundle; do
    [ -d "$bundle" ] && cp -R "$bundle" "$APP_DIR/Contents/Resources/"
done

echo "Ad-hoc signing (stable bundle ID: $BUNDLE_ID)..."
codesign --force --deep --sign - --identifier "$BUNDLE_ID" "$APP_DIR"

echo "Done: $APP_DIR"
