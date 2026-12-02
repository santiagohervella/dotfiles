#!/bin/bash

while true; do
  IFS='|' read -r DATE TIME PERIOD <<< "$(date '+%a %b %-d|%-I:%M:%S|%p')"

  sketchybar --set clock label="$DATE" \
             --set clock_time label="$TIME" \
             --set clock_period label="$PERIOD" || exit 0

  perl -MTime::HiRes=time,sleep -e 'sleep(1.01 - (time - int(time)))'
done
