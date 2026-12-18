#!/bin/bash
# Checks the expected chess results with a second, independent implementation in Python.
# It covers perft, eval, play and best; the errors suite is checked only by the main model.
# best takes several minutes.  Usage: bash tools/crosscheck/run.sh [suite ...]
cd "$(dirname "$0")"
T=../../app/tests/chess-tool
for S in "${@:-perft eval play best}"; do for X in $S; do python3 tool_b.py "$T/$X.in" "$T/$X.expected"; done; done
