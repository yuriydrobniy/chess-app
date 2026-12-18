#!/bin/bash
# Copies this app package into <project-folder>/spec and replaces the old copy there.
#   bash <repository>/kit/install.sh <project-folder>
# Copied: app/, kit/, BUILDER.md, VERSION, CHANGES.md, LICENSE.
# Not copied: tools/ (maintainer tools), README.md, CLAUDE.md.
# Nothing outside <project-folder>/spec is changed.
# If the repository is a git clone and has the tag v<old version>, the script
# also writes spec/changes/<old>-to-<new>.diff with the exact changes.
# Uses only tools that macOS includes (git comes with the Command Line Tools).
set -euo pipefail
SRC="$(cd "$(dirname "$0")/.." && pwd)"
[ $# -eq 1 ] || { echo "Usage: bash kit/install.sh <project-folder>" >&2; exit 2; }
for F in app/app.json kit/lib.sh BUILDER.md VERSION CHANGES.md LICENSE; do
  [ -e "$SRC/$F" ] || { echo "$SRC is not a complete package: $F is missing." >&2; exit 2; }
done
mkdir -p "$1"
DEST="$(cd "$1" && pwd)"
case "$DEST/" in "$SRC/"*) echo "The project folder must be outside the package folder." >&2; exit 2 ;; esac
case "$SRC/" in "$DEST/spec/"*) echo "This is already the project's copy. Run the script from the original package." >&2; exit 2 ;; esac

NEW="$(cat "$SRC/VERSION")"

if [ -e "$DEST/spec" ] && [ ! -f "$DEST/spec/VERSION" ]; then
  echo "$DEST/spec exists but is not a copy of a package. Rename it first." >&2
  exit 2
fi
if [ -e "$DEST/SPEC.md" ] || [ -e "$DEST/test-data" ]; then
  echo "$DEST has package files from a version before 0.5." >&2
  echo "Update it to 0.5.3 first, or move these files away." >&2
  exit 2
fi

# The version the project was built for: the old copy, else DECISIONS.md.
OLD=""
[ -f "$DEST/spec/VERSION" ] && OLD="$(cat "$DEST/spec/VERSION")"
if [ -z "$OLD" ] && [ -f "$DEST/DECISIONS.md" ]; then
  OLD="$(sed -n '1s/^Spec version: *\([0-9][0-9.]*\).*/\1/p' "$DEST/DECISIONS.md")"
fi

# The project already has an app if it had a package copy or app files.
EXISTING=no
if [ -f "$DEST/spec/VERSION" ] || [ -e "$DEST/DECISIONS.md" ] || [ -e "$DEST/Package.swift" ]; then
  EXISTING=yes
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
EXCLUDES=(--exclude '.DS_Store' --exclude '.idea' --exclude '.git' --exclude '.claude')
tar -C "$SRC" "${EXCLUDES[@]}" -cf - app kit BUILDER.md VERSION CHANGES.md LICENSE | tar -C "$STAGE" -xf -
chmod +x "$STAGE/kit/"*.sh "$STAGE/kit/platform/"*/*.sh

DIFF=""
if [ "$EXISTING" = "yes" ] && [ -n "$OLD" ] && [ "$OLD" != "$NEW" ] \
   && command -v git >/dev/null 2>&1 && git -C "$SRC" rev-parse --git-dir >/dev/null 2>&1 \
   && git -C "$SRC" rev-parse -q --verify "refs/tags/v$OLD" >/dev/null; then
  DIFF="changes/$OLD-to-$NEW.diff"
  mkdir -p "$STAGE/changes"
  git -C "$SRC" diff -M --no-color "v$OLD" -- . \
    ':(exclude)tools' ':(exclude)maintainer' ':(exclude)README.md' ':(exclude)CLAUDE.md' ':(exclude).gitignore' \
    > "$STAGE/$DIFF"
fi

rm -rf "$DEST/spec"
mv "$STAGE" "$DEST/spec"
trap - EXIT
chmod 755 "$DEST/spec"

if [ "$EXISTING" = "no" ]; then SHOWN="none"; else SHOWN="${OLD:-unknown}"; fi
echo "Package in $DEST/spec: version $SHOWN -> $NEW"
echo
TESTS="bash spec/kit/run-tests.sh"
[ -d "$SRC/app/design" ] || TESTS="bash spec/kit/run-tests.sh --no-pictures"
echo "Prompt for the agent in $DEST:"
if [ "$EXISTING" = "no" ]; then
  echo "  Read spec/BUILDER.md and build the app exactly as specified."
else
  if [ "$OLD" = "$NEW" ]; then
    FROM="again, but it is still version $NEW. Make sure the existing code follows it."
  elif [ -n "$DIFF" ]; then
    FROM="from version $OLD to $NEW. Read spec/BUILDER.md, then spec/CHANGES.md and spec/$DIFF, and apply every change after $OLD to the existing code."
  elif [ -n "$OLD" ]; then
    FROM="from version $OLD to $NEW. Read spec/BUILDER.md, then spec/CHANGES.md, and apply every change after $OLD to the existing code."
  else
    FROM="to version $NEW. The version the app was built for is unknown. Read spec/BUILDER.md and change the existing code until it follows version $NEW."
  fi
  echo "  The package in spec/ was updated $FROM Do not start again from nothing."
  echo "  Write \"Spec version: $NEW\" as the first line of DECISIONS.md and update the rest of it."
  echo "  Run bash spec/kit/build.sh and $TESTS until all tests pass."
fi
