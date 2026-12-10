#!/bin/bash

source "$CONFIG_DIR/look.sh"

AIRPODS="Santi’s AirPods Pro 3"

has_airpods_output() {
  SwitchAudioSource -a -t output | grep -qxF "$AIRPODS"
}

connect_airpods() {
  ADDRESS="$(system_profiler -json SPBluetoothDataType | jq -r --arg name "$AIRPODS" '
    .SPBluetoothDataType[0]
    | [(.device_connected // [])[], (.device_not_connected // [])[]]
    | map(to_entries[0] | select(.key == $name) | .value)
    | max_by(.device_firmwareVersion)
    | .device_address // empty
  ')"

  [ -z "$ADDRESS" ] && return
  blueutil --connect "$ADDRESS"

  for _ in $(seq 1 10); do
    has_airpods_output && return
    sleep 1
  done
}

show_status() {
  sketchybar --set "$NAME.status" label="$1" label.color=$2 \
             --set "$NAME" popup.drawing=on
}

if [ "$SENDER" = "mouse.clicked" ]; then
  if ! has_airpods_output; then
    show_status "Connecting to AirPods…" $TEXT_COLOR
    connect_airpods
  fi

  if has_airpods_output; then
    SwitchAudioSource -t output -s "$AIRPODS" >/dev/null
  else
    show_status "AirPods unavailable" $RED
    sleep 3
  fi

  sketchybar --set "$NAME" popup.drawing=off
fi

OUTPUT="$(SwitchAudioSource -c -t output -f json)"
OUTPUT_NAME="$(echo "$OUTPUT" | jq -r '.name')"
OUTPUT_UID="$(echo "$OUTPUT" | jq -r '.uid')"

if [[ "$OUTPUT_NAME" == *AirPods* ]]; then
  ICON="􀪷"
elif [ "$OUTPUT_UID" = "BuiltInSpeakerDevice" ]; then
  [ "$(osascript -e 'output muted of (get volume settings)')" = "true" ] && ICON="􀊣" || ICON="􀊩"
else
  ICON="􀝎"
fi

sketchybar --set "$NAME" icon="$ICON"
