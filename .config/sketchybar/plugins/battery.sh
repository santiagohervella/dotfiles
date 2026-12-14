#!/bin/bash

source "$CONFIG_DIR/look.sh"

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

COLOR=$MUTED_COLOR
BAR=$BAR_COLOR

if echo "$BATTERY" | grep -q "AC Power"; then
  ICON="􀢋"
elif [ "$PERCENTAGE" -lt 10 ]; then
  COLOR=$TEXT_COLOR
  BAR=$RED
elif [ "$PERCENTAGE" -le 20 ]; then
  COLOR=$RED
fi

sketchybar --bar color=$BAR \
           --set "$NAME" icon="${PERCENTAGE}%" label="$ICON" icon.color=$COLOR label.color=$COLOR
