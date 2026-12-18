#!/bin/bash
# Draws every screen state in spec/app/tests/pictures/cases.tsv with the built app
# into reference-pictures/ in the project folder.
# After a person has approved them, copy that folder into the package as app/design/.
# Start it with: bash spec/kit/make-pictures.sh
set -euo pipefail
source "$(dirname "$0")/../../lib.sh"

APP="build/$(app_value name).app/Contents/MacOS/$(app_value executable)"
[ -x "$APP" ] || { echo "Run bash spec/kit/build.sh first" >&2; exit 2; }
mkdir -p reference-pictures
# perl sets a time limit of 30 seconds, because macOS has no timeout command.
FAILED=0
while IFS=$'\t' read -r NAME INPUT STATE; do
  [ -n "$NAME" ] || continue
  CODE=0
  perl -e 'alarm shift; exec @ARGV or exit 127' 30 \
    "$APP" --snapshot "spec/app/tests/pictures/$INPUT.json" "$STATE" "reference-pictures/$NAME.png" < /dev/null || CODE=$?
  if [ "$CODE" -eq 0 ]; then
    echo "reference-pictures/$NAME.png"
  else
    FAILED=1
    [ "$CODE" -eq 142 ] && WHY="stopped after 30 seconds" || WHY="exit code $CODE"
    echo "FAILED  $NAME ($STATE): $WHY" >&2
  fi
done < spec/app/tests/pictures/cases.tsv
[ "$FAILED" -eq 0 ] || { echo "Some pictures were not made." >&2; exit 1; }
