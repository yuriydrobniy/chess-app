#!/bin/bash
# Checks the built app. Option: --no-pictures
#   bash spec/kit/run-tests.sh
# Starts the script of the platform that spec/app/app.json names.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
platform_script run-tests.sh "$@"
