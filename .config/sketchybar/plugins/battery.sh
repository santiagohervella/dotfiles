#!/bin/bash

BATTERY="$(pmset -g batt)"
PERCENTAGE="$(echo "$BATTERY" | grep -Eo "\d+%" | cut -d% -f1)"

if [ "$PERCENTAGE" = "" ]; then
  exit 0
fi

case "$PERCENTAGE" in
  9[0-9]|100) ICON="􀛨" ;;
  [6-8][0-9]) ICON="􀺸" ;;
  [3-5][0-9]) ICON="􀺶" ;;
  [1-2][0-9]) ICON="􀛩" ;;
  *) ICON="􀛪" ;;
esac

if echo "$BATTERY" | grep -q "AC Power"; then
  ICON="􀢋"
fi

sketchybar --set "$NAME" icon="${PERCENTAGE}%" label="$ICON"
