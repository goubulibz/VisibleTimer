#!/bin/bash
# Package VisibleTimer.app into a drag-to-install DMG.
# Pure hdiutil — no Homebrew/create-dmg needed, runs fine in CI.
#
#   ./Scripts/make-dmg.sh
#   VERSION=1.2.0 ./Scripts/make-dmg.sh
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${VERSION:-0.2.0}"
APP="VisibleTimer/VisibleTimer.app"
DMG="dist/VisibleTimer-${VERSION}.dmg"
VOL="Visible Timer"

# 1. Build the app (universal, with icon).
VERSION="$VERSION" ./VisibleTimer/build.sh

# 2. Stage the DMG contents: the app + a shortcut to /Applications.
stage="$(mktemp -d)"
cp -R "$APP" "$stage/"
ln -s /Applications "$stage/Applications"

# 3. Create the compressed DMG.
mkdir -p dist
rm -f "$DMG"
hdiutil create \
  -volname "$VOL" \
  -srcfolder "$stage" \
  -fs HFS+ \
  -format UDZO \
  -ov "$DMG" >/dev/null
rm -rf "$stage"

echo "Created $DMG"
