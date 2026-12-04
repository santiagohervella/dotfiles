#!/bin/bash

if [ "$SENDER" = "mouse.clicked" ]; then
  sketchybar --set "$NAME" label.drawing=on icon.padding_right=4
  sleep 5
  sketchybar --set "$NAME" label.drawing=off icon.padding_right=8
  exit 0
fi

AUDIO_DEVICES="$(system_profiler -json SPAudioDataType | jq -c '[.SPAudioDataType[0]._items[]._name]')"

DEVICE="$(system_profiler -json SPBluetoothDataType | jq -c --argjson audio "$AUDIO_DEVICES" '
  .SPBluetoothDataType[0].device_connected // []
  | map(to_entries[0])
  | map(select(.value.device_minorType | IN("Headphones", "Headset", "Speaker")))
  | map(select(.key | IN($audio[])))
  | first // empty
  | {
      name: .key,
      battery: ([.value.device_batteryLevelLeft, .value.device_batteryLevelRight, .value.device_batteryLevelMain]
        | map(select(.) | rtrimstr("%") | tonumber)
        | min)
    }
')"

if [ -z "$DEVICE" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

DEVICE_NAME="$(echo "$DEVICE" | jq -r '.name')"
BATTERY="$(echo "$DEVICE" | jq -r '.battery // empty')"

if [[ "$DEVICE_NAME" == *AirPods* ]]; then
  ICON="􀪷"
else
  ICON="􀑈"
fi

sketchybar --set "$NAME" drawing=on icon="$ICON" label="${BATTERY:+${BATTERY}%}"
