#!/bin/bash

CORES="$(sysctl -n hw.logicalcpu)"
USAGE="$(ps -A -o %cpu | awk -v cores="$CORES" '{ total += $1 } END { usage = total / cores / 100; print (usage > 1 ? 1 : usage) }')"
PERCENTAGE="$(awk -v usage="$USAGE" 'BEGIN { printf "%d", usage * 100 }')"

sketchybar --push "$NAME" "$USAGE" \
           --set "$NAME" label="${PERCENTAGE}%"
