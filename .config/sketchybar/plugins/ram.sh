#!/bin/bash

source "$CONFIG_DIR/look.sh"

case "$SENDER" in
  mouse.clicked) exec "$CONFIG_DIR/plugins/top_processes.sh" mem ;;
  mouse.exited.global) exec sketchybar --set "$NAME" popup.drawing=off ;;
esac

PRESSURE="$((100 - $(sysctl -n kern.memorystatus_level)))"

case "$(sysctl -n kern.memorystatus_vm_pressure_level)" in
  4) COLOR=$RED ;;
  2) COLOR=$YELLOW ;;
  *) COLOR=$TEXT_COLOR ;;
esac

sketchybar --set "$NAME" label="${PRESSURE}%" label.color=$COLOR icon.color=$COLOR
