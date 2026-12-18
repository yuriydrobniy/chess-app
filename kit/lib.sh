# Shared by the kit scripts. Source it; do not run it.
# Sets SPEC (the package copy in the project), KIT, APP_DIR (spec/app) and
# PROJECT (the project folder), and makes PROJECT the current folder.
# Uses only tools that macOS includes.
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPEC="$(dirname "$KIT")"
APP_DIR="$SPEC/app"
[ "$(basename "$SPEC")" = "spec" ] || { echo "Put the package in a folder named spec inside the project folder." >&2; exit 2; }
[ -f "$APP_DIR/app.json" ] || { echo "spec/app/app.json is missing." >&2; exit 2; }
PROJECT="$(dirname "$SPEC")"
cd "$PROJECT"

# app_value KEY: prints one value from spec/app/app.json. KEY can be a path
# such as tools.0. For a list it prints the number of items.
app_value() { plutil -extract "$1" raw -o - "$APP_DIR/app.json"; }
# plutil ends each value with a newline; command substitution removes it.

# app_list KEY: prints each item of a list in spec/app/app.json on its own line.
app_list() {
  local n i
  n="$(app_value "$1" 2>/dev/null)" || return 0
  for ((i = 0; i < n; i++)); do app_value "$1.$i"; done
}

# platform_script NAME ARGS...: runs NAME from the platform folder of this app.
platform_script() {
  local name="$1" platform
  shift
  platform="$(app_value platform)" || { echo "app.json has no platform." >&2; exit 2; }
  [ -f "$KIT/platform/$platform/$name" ] || { echo "The kit has no $name for platform $platform." >&2; exit 2; }
  exec bash "$KIT/platform/$platform/$name" "$@"
}
