#!/bin/bash

source "$CONFIG_DIR/look.sh"

VPNS=()

if pgrep -qf acvc-openvpn; then
  VPNS+=("AWS")
fi

if scutil --nc status Tailscale | head -1 | grep -q "^Connected"; then
  VPNS+=("Tailscale")
fi

if [ ${#VPNS[@]} -eq 0 ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

LABEL="$(IFS='+'; echo "${VPNS[*]}" | sed 's/+/ + /g')"

if [ ${#VPNS[@]} -gt 1 ]; then
  COLOR=$RED
else
  COLOR=$TEXT_COLOR
fi

sketchybar --set "$NAME" drawing=on label="$LABEL" icon.color=$COLOR label.color=$COLOR
