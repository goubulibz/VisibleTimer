#!/bin/bash
# Build VisibleTimer.app (macOS) as a universal binary with icon, using swiftc.
# No full Xcode required — Command Line Tools are enough.
#
#   ./build.sh            # build for release (universal: arm64 + x86_64)
#   VERSION=1.2.0 ./build.sh
set -euo pipefail
cd "$(dirname "$0")"

APP="VisibleTimer.app"
VERSION="${VERSION:-0.2.0}"
BUILD="${BUILD:-1}"
SOURCES=(Sources/TimerModel.swift Sources/Localization.swift Sources/DiscView.swift Sources/ContentView.swift Sources/App.swift)

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>VisibleTimer</string>
  <key>CFBundleDisplayName</key><string>Visible Timer</string>
  <key>CFBundleIdentifier</key><string>com.goubulibz.visibletimer</string>
  <key>CFBundleVersion</key><string>${BUILD}</string>
  <key>CFBundleShortVersionString</key><string>${VERSION}</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleExecutable</key><string>VisibleTimer</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHumanReadableCopyright</key><string>MIT License</string>
</dict></plist>
PLIST

cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

# Compile one slice per architecture, then lipo into a universal binary.
tmp="$(mktemp -d)"
for arch in arm64 x86_64; do
  echo "Compiling $arch..."
  swiftc -O -parse-as-library \
    -target "${arch}-apple-macos14.0" \
    "${SOURCES[@]}" \
    -o "$tmp/VisibleTimer-$arch"
done
lipo -create "$tmp/VisibleTimer-arm64" "$tmp/VisibleTimer-x86_64" \
  -output "$APP/Contents/MacOS/VisibleTimer"
rm -rf "$tmp"

# Ad-hoc sign so Gatekeeper doesn't complain about a broken/unsigned Mach-O.
codesign --force --deep --sign - "$APP" 2>/dev/null || true

echo "Built $APP ($VERSION) — $(lipo -archs "$APP/Contents/MacOS/VisibleTimer")"
