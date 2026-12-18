#!/bin/bash
# Checks the rule IDs of an app package (kit/method/rules.md). For the maintainer.
#   bash kit/check-rules.sh            checks app/ next to kit/
#   bash kit/check-rules.sh <app-dir>  checks another app folder
# A rule is defined where its ID starts a bullet, a numbered item or a paragraph in a
# .md file of the app folder, written as `R-NAME-1`. Tests name the rules they check:
#   tests/scripts/*.script   in the second line: "# Rules: R-A-1 R-B-2"
#   tests/rules.tsv          "<test><TAB><IDs>", for tests that cannot hold a comment;
#                            the test "not-tested" lists rules that no test can check
#   CHECKLIST.md             "(Rules: R-A-1 R-B-2)" at the end of a step
# Errors (exit code 1): an ID defined twice, an unknown ID, a script without a rules line.
# Report: every rule that nothing names.
set -euo pipefail
APP="${1:-$(cd "$(dirname "$0")/.." && pwd)/app}"
[ -d "$APP" ] || { echo "No app folder: $APP" >&2; exit 2; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Definitions: file and ID, one per line.
for F in "$APP"/*.md; do
  [ "$(basename "$F")" = "CHECKLIST.md" ] && continue
  awk -v f="$(basename "$F")" '
    /^```/ { code = !code; next }
    code { next }
    match($0, /^(- |[0-9]+\. )?`R-[A-Z0-9]+-[0-9]+`/) {
      s = substr($0, RSTART, RLENGTH); sub(/^[^`]*`/, "", s); sub(/`$/, "", s); print f "\t" s
    }' "$F"
done > "$TMP/defined"

# References: where and ID, one per line.
ERRORS=0
for S in "$APP"/tests/scripts/*.script; do
  [ -f "$S" ] || continue
  LINE="$(sed -n '2p' "$S")"
  case "$LINE" in
    "# Rules: "*) for ID in ${LINE#\# Rules: }; do printf '%s\t%s\n' "scripts/$(basename "$S")" "$ID"; done ;;
    *) echo "ERROR  $(basename "$S"): line 2 is not \"# Rules: ...\""; ERRORS=1 ;;
  esac
done > "$TMP/used"
if [ -f "$APP/tests/rules.tsv" ]; then
  grep -v '^#' "$APP/tests/rules.tsv" | while IFS=$'\t' read -r TEST IDS; do
    [ -n "$TEST" ] || continue
    for ID in $IDS; do printf '%s\t%s\n' "$TEST" "$ID"; done
  done >> "$TMP/used"
fi
if [ -f "$APP/CHECKLIST.md" ]; then
  awk 'match($0, /\(Rules: [^)]*\)/) {
         s = substr($0, RSTART + 8, RLENGTH - 9); n = split(s, a, " ")
         for (i = 1; i <= n; i++) print "CHECKLIST.md\t" a[i]
       }' "$APP/CHECKLIST.md" >> "$TMP/used"
fi
# Errors above came from the script loop's own output; move them out of the list.
grep '^ERROR' "$TMP/used" && ERRORS=1
grep -v '^ERROR' "$TMP/used" > "$TMP/refs" || true

cut -f2 "$TMP/defined" | sort > "$TMP/ids"
DUP="$(uniq -d "$TMP/ids")"
[ -z "$DUP" ] || { echo "ERROR  defined more than once: $DUP"; ERRORS=1; }
while IFS=$'\t' read -r WHERE ID; do
  grep -qxF "$ID" "$TMP/ids" || { echo "ERROR  $WHERE names $ID, which is not defined"; ERRORS=1; }
done < "$TMP/refs"

cut -f2 "$TMP/refs" | sort -u > "$TMP/named"
UNNAMED="$(sort -u "$TMP/ids" | comm -23 - "$TMP/named")"
TOTAL="$(sort -u "$TMP/ids" | wc -l | tr -d ' ')"
NOTTESTED="$(awk -F'\t' '$1 == "not-tested"' "$TMP/refs" | wc -l | tr -d ' ')"
if [ -n "$UNNAMED" ]; then
  echo "Rules that no test, checklist step or not-tested line names:"
  for ID in $UNNAMED; do printf '  %s (%s)\n' "$ID" "$(awk -F'\t' -v id="$ID" '$2 == id { print $1 }' "$TMP/defined")"; done
fi
echo "$TOTAL rules, $(wc -l < "$TMP/named" | tr -d ' ') named, $NOTTESTED marked not-tested, $(printf '%s' "$UNNAMED" | grep -c . || true) not named."
[ "$ERRORS" -eq 0 ] || { echo "RULE CHECK FAILED"; exit 1; }
[ -z "$UNNAMED" ] || { echo "RULE CHECK FAILED: name every rule"; exit 1; }
echo "RULE CHECK OK"
