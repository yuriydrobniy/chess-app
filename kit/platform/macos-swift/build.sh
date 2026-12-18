#!/bin/bash
# Builds the macOS app from Package.swift and Sources/ in the project folder.
# Start it with: bash spec/kit/build.sh
# The app name, targets, resources and bundle values come from spec/app/app.json.
set -euo pipefail
source "$(dirname "$0")/../../lib.sh"

fail() { echo "BUILD FAILED: $1" >&2; exit 1; }

NAME="$(app_value name)"
EXE="$(app_value executable)"
MIN="$(app_value minimumSystem)"

[ "$(uname -s)" = "Darwin" ] || fail "this build needs macOS"
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge "${MIN%%.*}" ] || fail "macOS $MIN or newer is needed"
xcrun --find swift >/dev/null 2>&1 || fail "Swift is missing. Run: xcode-select --install"
[ -f Package.swift ] || fail "Package.swift does not exist yet"

if grep -Eq '\.package\(|binaryTarget' Package.swift; then
  fail "external packages are not allowed"
fi

swift build -c release
BIN="$(swift build -c release --show-bin-path)"
[ -x "$BIN/$EXE" ] || fail "target $EXE was not built"
mkdir -p build
while IFS= read -r TOOL; do
  [ -x "$BIN/$TOOL" ] || fail "target $TOOL was not built"
  cp "$BIN/$TOOL" "build/$TOOL"
done < <(app_list tools)

APP="build/$NAME.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/$EXE" "$APP/Contents/MacOS/$EXE"
while IFS= read -r RES; do
  [ -e "spec/app/$RES" ] || fail "spec/app/$RES is missing"
  cp -R "spec/app/$RES" "$APP/Contents/Resources/$(basename "$RES")"
done < <(app_list resources)

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleDisplayName</key><string>$NAME</string>
  <key>CFBundleExecutable</key><string>$EXE</string>
  <key>CFBundleIdentifier</key><string>$(app_value bundleId)</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>$NAME</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSApplicationCategoryType</key><string>$(app_value category)</string>
  <key>LSMinimumSystemVersion</key><string>$MIN</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST
plutil -lint -s "$APP/Contents/Info.plist" || fail "Info.plist is not valid"

# Local signature. It needs no Apple Developer account.
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

echo "BUILD OK: $PWD/$APP"
