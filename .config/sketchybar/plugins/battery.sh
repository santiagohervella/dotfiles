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

COLOR=0xffffffff

if echo "$BATTERY" | grep -q "AC Power"; then
  ICON="􀢋"
elif [ "$PERCENTAGE" -le 20 ]; then
  COLOR=0xffff453a
fi

sketchybar --set "$NAME" icon="${PERCENTAGE}%" label="$ICON" icon.color=$COLOR label.color=$COLOR
