#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT_DIR/VERSION")"
IDENTITY="${LIBBY_SIGNING_IDENTITY:-Apple Development: elliot@elliotreich.com (47433846K8)}"
APP="$ROOT_DIR/build/LibbyMac.app"
ARCHIVE="$ROOT_DIR/dist/LibbyMac-$VERSION-macOS.zip"

if [[ -z "$IDENTITY" || "$IDENTITY" == "-" ]] || ! security find-identity -v -p codesigning | grep -Fq "$IDENTITY"; then
  echo "A valid Apple Development or Developer ID signing identity is required. Ad-hoc signing is not supported." >&2
  exit 1
fi

swift build --package-path "$ROOT_DIR" -c release --arch arm64
BIN_DIR="$(swift build --package-path "$ROOT_DIR" -c release --show-bin-path)"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/LibbyMac" "$APP/Contents/MacOS/LibbyMac"
cp "$ROOT_DIR/Resources/LibbyMac.icns" "$APP/Contents/Resources/LibbyMac.icns"
cp "$ROOT_DIR/Resources/Info.plist" "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion ${VERSION//./}" "$APP/Contents/Info.plist"

codesign --force --options runtime --timestamp --entitlements "$ROOT_DIR/Resources/LibbyMac.entitlements" --sign "$IDENTITY" "$APP"
codesign --verify --deep --strict "$APP"
mkdir -p "$ROOT_DIR/dist"
rm -f "$ARCHIVE"
ditto -c -k --norsrc --keepParent "$APP" "$ARCHIVE"
shasum -a 256 "$ARCHIVE"
echo "$ARCHIVE"
