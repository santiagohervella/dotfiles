#!/bin/bash

HARDWARE_PORTS="$(networksetup -listallhardwareports)"
WIFI_DEVICE="$(echo "$HARDWARE_PORTS" | awk '/Hardware Port: Wi-Fi/ { getline; print $2 }')"
WIRED_DEVICES="$(echo "$HARDWARE_PORTS" | awk '/Hardware Port:/ { port = $0 } /^Device:/ { if (port !~ /Wi-Fi|Bridge/) print $2 }')"

show_glyph() {
  sketchybar --set "$NAME" icon="$1" icon.width=dynamic padding_left=0 padding_right=0 \
                           background.image.drawing=off
}

for DEVICE in $WIRED_DEVICES; do
  ADDRESS="$(ipconfig getifaddr "$DEVICE")"
  if [ -n "$ADDRESS" ] && [[ "$ADDRESS" != 169.254.* ]]; then
    show_glyph "􀤆"
    exit 0
  fi
done

if [ -z "$(ipconfig getifaddr "$WIFI_DEVICE")" ]; then
  show_glyph "􀙈"
  exit 0
fi

SIGNAL="$(system_profiler SPAirPortDataType | awk '/Signal \/ Noise/ { print $4; exit }')"

if [ "$SIGNAL" -ge -67 ]; then
  BARS=3
elif [ "$SIGNAL" -ge -75 ]; then
  BARS=2
else
  BARS=1
fi

sketchybar --set "$NAME" icon="" icon.width=22 padding_left=9 padding_right=5 \
                         background.image="$CONFIG_DIR/icons/wifi_$BARS.png" \
                         background.image.drawing=on
