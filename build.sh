#!/bin/bash
# Builds "build/Local Chess.app" from Package.swift and Sources/ in the project folder.
# Run it from anywhere: bash spec/build.sh
set -euo pipefail
SPEC="$(cd "$(dirname "$0")" && pwd)"
[ "$(basename "$SPEC")" = "spec" ] || { echo "Put the package in a folder named spec inside the project folder." >&2; exit 2; }
cd "$(dirname "$SPEC")"

fail() { echo "BUILD FAILED: $1" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || fail "this build needs macOS"
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 14 ] || fail "macOS 14 or newer is needed"
xcrun --find swift >/dev/null 2>&1 || fail "Swift is missing. Run: xcode-select --install"
[ -f Package.swift ] || fail "Package.swift does not exist yet"

if grep -Eq '\.package\(|binaryTarget' Package.swift; then
  fail "external packages are not allowed"
fi

swift build -c release
BIN="$(swift build -c release --show-bin-path)"
[ -x "$BIN/LocalChess" ] || fail "target LocalChess was not built"
[ -x "$BIN/chess-tool" ] || fail "target chess-tool was not built"

APP="build/Local Chess.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/LocalChess" "$APP/Contents/MacOS/LocalChess"
cp "$BIN/chess-tool" build/chess-tool
cp spec/design-values.json "$APP/Contents/Resources/"
cp -R spec/pieces "$APP/Contents/Resources/pieces"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleDisplayName</key><string>Local Chess</string>
  <key>CFBundleExecutable</key><string>LocalChess</string>
  <key>CFBundleIdentifier</key><string>local.chess.app</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>Local Chess</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.board-games</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST

# Local signature. It needs no Apple Developer account.
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

echo "BUILD OK: $PWD/$APP"
