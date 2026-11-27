#!/bin/bash

if [ -z "$(ipconfig getifaddr en0)" ]; then
  sketchybar --set "$NAME" icon="􀙈" icon.color=0xffffffff
  exit 0
fi

sketchybar --set "$NAME" icon="􀙇"

SIGNAL="$(system_profiler SPAirPortDataType | awk '/Signal \/ Noise/ { print $4; exit }')"

if [ "$SIGNAL" -ge -60 ]; then
  COLOR=0xffffffff
elif [ "$SIGNAL" -ge -70 ]; then
  COLOR=0xb3ffffff
else
  COLOR=0x66ffffff
fi

sketchybar --set "$NAME" icon.color=$COLOR
