#!/bin/bash
# Builds the app from the code in the project folder.
#   bash spec/kit/build.sh
# Starts the script of the platform that spec/app/app.json names.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
platform_script build.sh "$@"
