#!/bin/bash
# Builds the universal Release app and packages it as build/DevPlayground-<version>.dmg.
#
# Without credentials the app is ad-hoc signed: fine on this Mac; on other Macs Gatekeeper blocks the
# first launch until the user confirms in System Settings › Privacy & Security › Open Anyway.
# For distribution, set both variables to sign with a Developer ID, notarize and staple:
#   DEVELOPER_ID="Developer ID Application: Your Name (TEAMID)"
#   NOTARY_PROFILE=<profile created with: xcrun notarytool store-credentials>
set -euo pipefail
cd "$(dirname "$0")/.."

xcodegen generate --quiet
xcodebuild -project DevPlayground.xcodeproj -scheme DevPlayground -configuration Release \
    -destination "generic/platform=macOS" -derivedDataPath build/release build -quiet

APP="build/release/Build/Products/Release/Dev Playground.app"
VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$APP/Contents/Info.plist")
DMG="build/DevPlayground-$VERSION.dmg"

if [ -n "${DEVELOPER_ID:-}" ]; then
    # Hardened runtime is required for notarization. JavaScriptCore (practice GraphQL server) runs without JIT
    # under it unless the com.apple.security.cs.allow-jit entitlement is added — slower but functional.
    codesign --force --deep --options runtime --timestamp --sign "$DEVELOPER_ID" "$APP"
fi

STAGING=$(mktemp -d)
trap 'rm -rf "$STAGING"' EXIT
cp -R "$APP" "$STAGING/"
ln -s /Applications "$STAGING/Applications"
cp LICENSE.md THIRD_PARTY_NOTICES.md "$STAGING/"   # both licences require travelling with the app
rm -f "$DMG"
hdiutil create -quiet -volname "Dev Playground" -srcfolder "$STAGING" -ov -format UDZO "$DMG"

if [ -n "${DEVELOPER_ID:-}" ] && [ -n "${NOTARY_PROFILE:-}" ]; then
    codesign --sign "$DEVELOPER_ID" --timestamp "$DMG"
    xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
    xcrun stapler staple "$DMG"
fi

echo "$DMG"
