#!/bin/bash
# Draws the reference pictures with the built app into reference-pictures/.
#   bash spec/kit/make-pictures.sh
# Starts the script of the platform that spec/app/app.json names.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
platform_script make-pictures.sh "$@"
