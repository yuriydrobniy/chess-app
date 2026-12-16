#!/bin/bash
# Draws the 9 screen states with the built app into reference-pictures/ in the project folder.
# After a person has approved them, copy that folder into the package as design/.
#   bash spec/make-pictures.sh
set -euo pipefail
SPEC="$(cd "$(dirname "$0")" && pwd)"
[ "$(basename "$SPEC")" = "spec" ] || { echo "Put the package in a folder named spec inside the project folder." >&2; exit 2; }
cd "$(dirname "$SPEC")"

APP="build/Local Chess.app/Contents/MacOS/LocalChess"
[ -x "$APP" ] || { echo "Run bash spec/build.sh first" >&2; exit 2; }
mkdir -p reference-pictures
# perl sets a time limit of 30 seconds, because macOS has no timeout command.
FAILED=0
while IFS=$'\t' read -r NAME GAME STATE; do
  [ -n "$NAME" ] || continue
  CODE=0
  perl -e 'alarm shift; exec @ARGV or exit 127' 30 \
    "$APP" --snapshot "spec/test-data/pictures/$GAME.json" "$STATE" "reference-pictures/$NAME.png" < /dev/null || CODE=$?
  if [ "$CODE" -eq 0 ]; then
    echo "reference-pictures/$NAME.png"
  else
    FAILED=1
    [ "$CODE" -eq 142 ] && WHY="stopped after 30 seconds" || WHY="exit code $CODE"
    echo "FAILED  $NAME ($STATE): $WHY" >&2
  fi
done < spec/test-data/pictures/cases.tsv
[ "$FAILED" -eq 0 ] || { echo "Some pictures were not made." >&2; exit 1; }
