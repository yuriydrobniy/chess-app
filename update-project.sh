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

OLD="none"
[ -f "$DEST/spec/VERSION" ] && OLD="$(cat "$DEST/spec/VERSION")"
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
rm -rf "$DEST/spec"
mkdir "$DEST/spec"
tar -C "$SRC" --exclude '.DS_Store' --exclude '.idea' --exclude '.git' --exclude '.claude' --exclude 'maintainer' --exclude 'CLAUDE.md' --exclude 'README.md' -cf - . | tar -C "$DEST/spec" -xf -
chmod +x "$DEST/spec/"*.sh

echo "Package in $DEST/spec: version $OLD -> $NEW"
[ -z "$MOVED" ] || echo "Old package files moved to $DEST/$MOVED. Check them and delete the folder."
echo
if [ "$OLD" = "none" ]; then
  echo "Prompt for the agent in $DEST:"
  echo "  Read spec/SPEC.md and build the app exactly as specified."
else
  echo "Prompt for the agent in $DEST:"
  echo "  The package in spec/ was updated. Read spec/CHANGES.md, apply every change after the version at the top of DECISIONS.md, update DECISIONS.md, and run bash spec/build.sh and bash spec/run-tests.sh."
fi
