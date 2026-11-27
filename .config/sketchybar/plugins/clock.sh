#!/bin/bash

IFS='|' read -r DATE TIME PERIOD <<< "$(date '+%a %b %-d|%-I:%M:%S|%p')"

sketchybar --set clock label="$DATE" \
           --set clock_time label="$TIME" \
           --set clock_period label="$PERIOD"
