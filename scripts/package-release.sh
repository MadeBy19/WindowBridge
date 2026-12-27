#!/usr/bin/env bash
# Packages build/WindowBridge.app as a drag-to-Applications DMG plus a plain zip for a GitHub release.
# usage: scripts/package-release.sh [version]
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

VERSION="${1:-$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' build/WindowBridge.app/Contents/Info.plist)}"
APP="build/WindowBridge.app"
DMG="build/WindowBridge-${VERSION}-arm64.dmg"
# Only the compatibility image may match the suffix used by v0.4.0 and earlier.
LEGACY="build/kkguai-${VERSION}-macos-arm64.dmg"
ZIP="build/WindowBridge-${VERSION}-macos-arm64.zip"

[ -d "$APP" ] || { echo "Run ./scripts/build-app.sh --no-install first." >&2; exit 1; }

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

# The volume holds the app and a shortcut to /Applications, so installing is one drag.
ditto "$APP" "$STAGE/WindowBridge.app"
ln -s /Applications "$STAGE/Applications"

rm -f "$DMG" "$ZIP"
hdiutil create -quiet -volname "WindowBridge" -srcfolder "$STAGE" -ov -format UDZO "$DMG"
mv "$STAGE/WindowBridge.app" "$STAGE/kkguai.app"
hdiutil create -quiet -volname "WindowBridge" -srcfolder "$STAGE" -ov -format UDZO "$LEGACY"
ditto -c -k --sequesterRsrc --keepParent "$APP" "$ZIP"

# Same identity as the app, so the disk image itself verifies cleanly.
SIGN_ID="kkguai Self-Signed"
if security find-identity -v -p codesigning 2>/dev/null | grep -qF "$SIGN_ID"; then
	codesign --force --sign "$SIGN_ID" "$DMG" >/dev/null
    codesign --force --sign "$SIGN_ID" "$LEGACY" >/dev/null
fi

echo "$LEGACY"
echo "$DMG"
echo "$ZIP"
