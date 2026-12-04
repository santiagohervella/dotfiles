#!/bin/bash

source "$CONFIG_DIR/look.sh"

PRESSURE="$((100 - $(sysctl -n kern.memorystatus_level)))"

case "$(sysctl -n kern.memorystatus_vm_pressure_level)" in
  4) COLOR=$RED ;;
  2) COLOR=$YELLOW ;;
  *) COLOR=$TEXT_COLOR ;;
esac

sketchybar --set "$NAME" label="${PRESSURE}%" label.color=$COLOR icon.color=$COLOR
