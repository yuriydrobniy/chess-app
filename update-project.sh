#!/bin/bash
# Copies this package into <project-folder>/spec and replaces the old copy there.
# maintainer/, CLAUDE.md and README.md are not for the builder and are never copied.
#   bash ~/path/to/package/update-project.sh ~/path/to/project
# Nothing outside <project-folder>/spec is deleted. Package files from the old
# layout (directly in the project folder) are moved to old-package-files-<time>/.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
[ $# -eq 1 ] || { echo "Usage: bash update-project.sh <project-folder>" >&2; exit 2; }
mkdir -p "$1"
DEST="$(cd "$1" && pwd)"
case "$DEST/" in "$SRC/"*) echo "The project folder must be outside the package folder." >&2; exit 2 ;; esac
case "$SRC/" in "$DEST/spec/"*) echo "This is already the project's copy. Run the script from the original package." >&2; exit 2 ;; esac

NEW="$(cat "$SRC/VERSION")"

# One-time move from the old layout.
MOVED=""
for F in SPEC.md engine-rules.md design-values.json build.sh run-tests.sh CHECKLIST.md CHANGES.md VERSION pieces test-data tools design; do
  if [ -e "$DEST/$F" ]; then
    [ -n "$MOVED" ] || MOVED="old-package-files-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$DEST/$MOVED"
    mv "$DEST/$F" "$DEST/$MOVED/"
  fi
done

if [ -e "$DEST/spec" ] && [ ! -f "$DEST/spec/VERSION" ]; then
  echo "$DEST/spec exists but is not a copy of this package. Rename it first." >&2
  exit 2
fi

# Find the version the project was built for. An old-layout project has no
# VERSION file before 0.5, but its SPEC.md has a line "Version X (draft), ...".
OLD=""
if [ -f "$DEST/spec/VERSION" ]; then
  OLD="$(cat "$DEST/spec/VERSION")"
elif [ -n "$MOVED" ] && [ -f "$DEST/$MOVED/VERSION" ]; then
  OLD="$(cat "$DEST/$MOVED/VERSION")"
elif [ -n "$MOVED" ] && [ -f "$DEST/$MOVED/SPEC.md" ]; then
  OLD="$(sed -n 's/^Version \([0-9][0-9.]*\).*/\1/p' "$DEST/$MOVED/SPEC.md" | head -1)"
fi
if [ -z "$OLD" ] && [ -f "$DEST/DECISIONS.md" ]; then
  OLD="$(sed -n '1s/^Spec version: *\([0-9][0-9.]*\).*/\1/p' "$DEST/DECISIONS.md")"
fi

# The project already has an app if it had a package copy or app files.
EXISTING=no
if [ -f "$DEST/spec/VERSION" ] || [ -n "$MOVED" ] || [ -e "$DEST/DECISIONS.md" ] || [ -e "$DEST/Package.swift" ]; then
  EXISTING=yes
fi
rm -rf "$DEST/spec"
mkdir "$DEST/spec"
tar -C "$SRC" --exclude '.DS_Store' --exclude '.idea' --exclude '.git' --exclude '.claude' --exclude 'maintainer' --exclude 'CLAUDE.md' --exclude 'README.md' -cf - . | tar -C "$DEST/spec" -xf -
chmod +x "$DEST/spec/"*.sh

if [ "$EXISTING" = "no" ]; then SHOWN="none"; else SHOWN="${OLD:-unknown}"; fi
echo "Package in $DEST/spec: version $SHOWN -> $NEW"
[ -z "$MOVED" ] || echo "Old package files moved to $DEST/$MOVED. Check them and delete the folder."
echo
TESTS="bash spec/run-tests.sh"
[ -d "$SRC/design" ] || TESTS="bash spec/run-tests.sh --no-pictures"
echo "Prompt for the agent in $DEST:"
if [ "$EXISTING" = "no" ]; then
  echo "  Read spec/SPEC.md and build the app exactly as specified."
else
  if [ "$OLD" = "$NEW" ]; then
    FROM="again, but it is still version $NEW. Make sure the existing code follows it."
  elif [ -n "$OLD" ]; then
    FROM="from version $OLD to $NEW. Read spec/CHANGES.md and apply every change after $OLD to the existing code."
  else
    FROM="to version $NEW. The version the app was built for is unknown. Read spec/SPEC.md and spec/CHANGES.md, and change the existing code until it follows version $NEW."
  fi
  echo "  The package in spec/ was updated $FROM Do not start again from nothing."
  echo "  Write \"Spec version: $NEW\" as the first line of DECISIONS.md and update the rest of it."
  [ -z "$MOVED" ] || echo "  Do not use the old files in $MOVED/."
  echo "  Run bash spec/build.sh and $TESTS until all tests pass."
fi
