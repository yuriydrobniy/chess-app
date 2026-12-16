#!/bin/bash
# Checks the app made by spec/build.sh.
#   bash spec/run-tests.sh                 all tests
#   bash spec/run-tests.sh --no-pictures   everything except the picture comparison
set -uo pipefail
SPEC="$(cd "$(dirname "$0")" && pwd)"
[ "$(basename "$SPEC")" = "spec" ] || { echo "Put the package in a folder named spec inside the project folder." >&2; exit 2; }
cd "$(dirname "$SPEC")"

PICTURES=yes
case "${1:-}" in
  "") ;;
  --no-pictures) PICTURES=no ;;
  *) echo "Unknown option: $1" >&2; exit 2 ;;
esac

TOOL="build/chess-tool"
APP="build/Local Chess.app/Contents/MacOS/LocalChess"
OUT="test-output"

# Runs a command with a time limit in seconds. macOS has no timeout command, so
# perl sets an alarm and then becomes the command. Exit code 142 means: time is over.
# This stops an app that opens a window in script or snapshot mode.
SCRIPT_LIMIT=60
PICTURE_LIMIT=30
limit() { perl -e 'alarm shift; exec @ARGV or exit 127' "$@"; }
timed_out() { [ "$1" -eq 142 ] && echo " (stopped after $2 seconds: does the app open a window?)"; }
FAILED=0

[ -x "$TOOL" ] || { echo "Run bash spec/build.sh first" >&2; exit 2; }
mkdir -p "$OUT"

# ---- Chess rules, notation and computer moves ----
for SUITE in perft eval play errors best; do
  IN="spec/test-data/$SUITE.in"
  EXPECTED="spec/test-data/$SUITE.expected"
  ACTUAL="$OUT/$SUITE.actual"
  if [ ! -s "$IN" ] || [ ! -s "$EXPECTED" ]; then
    echo "FAIL  $SUITE: test data is missing"
    FAILED=1
    continue
  fi
  START=$SECONDS
  "$TOOL" < "$IN" > "$ACTUAL" 2> "$OUT/$SUITE.stderr"
  CODE=$?
  TIME=$((SECONDS - START))
  COUNT=$(wc -l < "$IN" | tr -d ' ')
  if [ "$CODE" -eq 0 ] && cmp -s "$EXPECTED" "$ACTUAL"; then
    echo "PASS  $SUITE ($COUNT tests, ${TIME}s)"
  else
    FAILED=1
    echo "FAIL  $SUITE (exit code $CODE). First differences:"
    awk '
      FILENAME == ARGV[1] { input[FNR] = $0; n = FNR; next }
      FILENAME == ARGV[2] { expected[FNR] = $0; next }
      { actual[FNR] = $0; a = FNR }
      END {
        for (i = 1; i <= n && shown < 3; i++)
          if (!(i in actual) || actual[i] != expected[i]) {
            print "  line " i ": " input[i]
            print "    expected: " expected[i]
            print "    actual:   " ((i in actual) ? actual[i] : "(no output)")
            shown++
          }
        if (a > n) print "  too many output lines: " a " instead of " n
      }' "$IN" "$EXPECTED" "$ACTUAL"
  fi
done

# ---- Behaviour scripts ----
SCRIPTS=0
SCRIPT_FAILED=0
for SCRIPT in spec/test-data/scripts/*.script; do
  NAME="$(basename "$SCRIPT" .script)"
  DATA="$(mktemp -d)"
  [ -f "spec/test-data/scripts/$NAME.json" ] && cp "spec/test-data/scripts/$NAME.json" "$DATA/game.json"
  limit "$SCRIPT_LIMIT" "$APP" --script "$SCRIPT" "$DATA" > "$OUT/$NAME.actual" 2> "$OUT/$NAME.stderr" < /dev/null
  CODE=$?
  rm -rf "$DATA"
  SCRIPTS=$((SCRIPTS + 1))
  if [ "$CODE" -ne 0 ] || ! cmp -s "spec/test-data/scripts/$NAME.expected" "$OUT/$NAME.actual"; then
    SCRIPT_FAILED=1
    echo "FAIL  script $NAME (exit code $CODE$(timed_out "$CODE" "$SCRIPT_LIMIT")). First difference:"
    diff "spec/test-data/scripts/$NAME.expected" "$OUT/$NAME.actual" | head -8 | sed 's/^/  /'
  fi
done
if [ "$SCRIPTS" -eq 0 ]; then
  echo "FAIL  scripts: spec/test-data/scripts is empty"
  FAILED=1
elif [ "$SCRIPT_FAILED" -eq 0 ]; then
  echo "PASS  scripts ($SCRIPTS scripts)"
else
  FAILED=1
fi

# ---- Pictures ----
if [ "$PICTURES" = "yes" ]; then
  COMPARE="build/compare-images"
  if ! swiftc -O -module-name CompareImages spec/tools/compare-images.swift -o "$COMPARE"; then
    echo "FAIL  pictures: the comparison tool does not compile"
    FAILED=1
  else
    while IFS=$'\t' read -r NAME GAME STATE; do
      [ -n "$NAME" ] || continue
      ACTUAL="$OUT/$NAME.png"
      rm -f "$ACTUAL"
      CODE=0
      [ -f "spec/design/$NAME.png" ] && { limit "$PICTURE_LIMIT" "$APP" --snapshot "spec/test-data/pictures/$GAME.json" "$STATE" "$ACTUAL" < /dev/null; CODE=$?; }
      if [ ! -f "spec/design/$NAME.png" ]; then
        echo "FAIL  picture $NAME: spec/design/$NAME.png is missing"
        FAILED=1
      elif [ "$CODE" -ne 0 ]; then
        echo "FAIL  picture $NAME: the app could not draw it (exit code $CODE$(timed_out "$CODE" "$PICTURE_LIMIT"))"
        FAILED=1
      elif RESULT=$("$COMPARE" "spec/design/$NAME.png" "$ACTUAL" 2>&1 < /dev/null); then
        echo "PASS  picture $NAME ($RESULT)"
      else
        echo "FAIL  picture $NAME ($RESULT). Compare spec/design/$NAME.png with $ACTUAL"
        FAILED=1
      fi
    done < spec/test-data/pictures/cases.tsv
  fi
fi

echo
if [ "$FAILED" -ne 0 ]; then
  echo "TESTS FAILED"
  exit 1
elif [ "$PICTURES" = "no" ]; then
  echo "TESTS OK (pictures not checked)"
else
  echo "ALL TESTS OK"
fi
