#!/bin/bash
# Builds the macOS app from Package.swift and Sources/ in the project folder.
# Start it with: bash spec/kit/build.sh
# The app name, targets, resources and bundle values come from spec/app/app.json.
# The resources are copied into the app and into build/Resources/ for the text tools.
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

# ---- Libraries (spec/kit/method/libraries.md) ----
# Every package in Package.swift must be in the "libraries" list of spec/app/app.json,
# with the same URL and the same exact version. Binary targets are never allowed.
grep -q 'binaryTarget' Package.swift && fail "binary targets are not allowed"
ALLOWED=""
PURE_MODULES=()
LIBS="$(app_value libraries 2>/dev/null)" || LIBS=0
for ((i = 0; i < LIBS; i++)); do
  ALLOWED+="$(app_value "libraries.$i.url") $(app_value "libraries.$i.version")"$'\n'
  if [ "$(app_value "libraries.$i.pure" 2>/dev/null)" = "true" ]; then
    while IFS= read -r MODULE; do PURE_MODULES+=("$MODULE"); done < <(app_list "libraries.$i.modules")
  fi
done
# Package.swift as one line; each .package( call up to its first ")".
while IFS= read -r CALL; do
  URL="$(sed -nE 's/.*url:[[:space:]]*"([^"]*)".*/\1/p' <<< "$CALL")"
  VERSION="$(sed -nE 's/.*exact:[[:space:]]*"([^"]*)".*/\1/p' <<< "$CALL")"
  [ -n "$URL" ] || fail "a package without a URL is not allowed: $CALL"
  [ -n "$VERSION" ] || fail "use .package(url: \"$URL\", exact: \"<version>\") with the version from spec/app/app.json"
  grep -qxF "$URL $VERSION" <<< "$ALLOWED" || fail "$URL $VERSION is not in the libraries list of spec/app/app.json"
done < <(tr '\n' ' ' < Package.swift | grep -oE '\.package\([^)]*\)')

# ---- Structure (spec/kit/method/architecture.md, section 4) ----
# check_part TARGET ALLOWED-IMPORT...: the target exists, imports only the allowed
# modules, and uses no files, clock, threads, random numbers or environment.
# Comment lines are skipped. The check reads only the source text.
check_part() {
  local target="$1" problems
  shift
  [ -d "Sources/$target" ] || fail "target $target is missing: Sources/$target does not exist"
  grep -q "name: *\"$target\"" Package.swift || fail "Package.swift has no target $target"
  problems="$(find "Sources/$target" -name '*.swift' -print0 | xargs -0 awk -v allowed=" $* " '
    FNR == 1 { block = 0 }
    {
      line = $0
      if (block) { if (line ~ /\*\//) { block = 0; sub(/.*\*\//, "", line) } else next }
      if (line ~ /\/\*/ && line !~ /\*\//) { block = 1; sub(/\/\*.*/, "", line) }
      gsub(/\/\*.*\*\//, "", line)
      sub(/\/\/.*/, "", line)
      if (line ~ /^[[:space:]]*(@[A-Za-z_]+[[:space:]]+)*import[[:space:]]/) {
        m = line
        sub(/^[[:space:]]*(@[A-Za-z_]+[[:space:]]+)*import[[:space:]]+/, "", m)
        sub(/^(typealias|struct|class|enum|protocol|let|var|func)[[:space:]]+/, "", m)
        sub(/[^A-Za-z0-9_].*/, "", m)
        if (index(allowed, " " m " ") == 0) print FILENAME ":" FNR ": imports " m
      }
      if (match(line, /(^|[^A-Za-z0-9_])(FileManager|UserDefaults|DispatchQueue|Thread|Timer|ProcessInfo|NSApplication|SystemRandomNumberGenerator|arc4random[a-z_]*)([^A-Za-z0-9_]|$)|(^|[^A-Za-z0-9_])Task[[:space:]]*[.{(]|(^|[^A-Za-z0-9_])Date[[:space:]]*\([[:space:]]*\)|\.random[[:space:]]*\(/))
        { word = substr(line, RSTART, RLENGTH); sub(/^[^A-Za-z.]/, "", word); print FILENAME ":" FNR ": uses " word }
    }')"
  if [ -n "$problems" ]; then
    echo "$problems" | head -20 | sed 's/^/  /' >&2
    fail "$target breaks the structure rules (spec/kit/method/architecture.md)"
  fi
}
CORE="$(app_value structure.core 2>/dev/null)" || fail "spec/app/app.json has no structure.core"
APPCORE="$(app_value structure.appCore 2>/dev/null)" || fail "spec/app/app.json has no structure.appCore"
check_part "$CORE" Foundation ${PURE_MODULES[@]+"${PURE_MODULES[@]}"}
# CoreGraphics gives the geometry of CGRect and CGPoint (contains, minX, offsetBy) for hit tests.
check_part "$APPCORE" Foundation CoreGraphics "$CORE" ${PURE_MODULES[@]+"${PURE_MODULES[@]}"}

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
# The resources go into the app and into build/Resources/ for the text tools.
rm -rf build/Resources
mkdir -p build/Resources
while IFS= read -r RES; do
  [ -e "spec/app/$RES" ] || fail "spec/app/$RES is missing"
  cp -R "spec/app/$RES" "$APP/Contents/Resources/$(basename "$RES")"
  cp -R "spec/app/$RES" "build/Resources/$(basename "$RES")"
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
