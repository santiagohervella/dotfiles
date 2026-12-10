#!/bin/bash

source "$CONFIG_DIR/look.sh"

PID="$(ioreg -l -w 0 -d 1 | grep -o '"kCGSSessionSecureInputPID"=[0-9]*' | grep -o '[0-9]*$')"

if [ -z "$PID" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

APP="$(ps -o comm= -p "$PID")"

sketchybar --set "$NAME" drawing=on label="${APP##*/}" icon.color=$RED label.color=$RED
