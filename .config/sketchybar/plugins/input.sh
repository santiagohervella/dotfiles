#!/bin/bash

LAYOUT="$(defaults export com.apple.HIToolbox - | plutil -extract "AppleSelectedInputSources.0.KeyboardLayout Name" raw -o - -)"

case "$LAYOUT" in
  "Dvorak") LABEL="DV" ;;
  "U.S.") LABEL="US" ;;
  "ABC") LABEL="ABC" ;;
  *) LABEL="$(echo "${LAYOUT:0:2}" | tr '[:lower:]' '[:upper:]')" ;;
esac

sketchybar --set "$NAME" label="$LABEL"
