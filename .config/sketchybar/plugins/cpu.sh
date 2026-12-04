#!/bin/bash

case "$SENDER" in
  mouse.clicked) exec "$CONFIG_DIR/plugins/top_processes.sh" cpu ;;
  mouse.exited.global) exec sketchybar --set "$NAME" popup.drawing=off ;;
esac

IDLE="$(iostat -c 2 -w 1 -n 0 | tail -1 | awk '{ print $3 }')"
USAGE="$(awk -v idle="$IDLE" 'BEGIN { printf "%.2f", (100 - idle) / 100 }')"

sketchybar --push "$NAME" "$USAGE" \
           --set "$NAME" label="$((100 - IDLE))%"
