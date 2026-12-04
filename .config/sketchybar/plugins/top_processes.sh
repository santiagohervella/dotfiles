#!/bin/bash

SORT="$1"
PARENT="$(sketchybar --query "$NAME")"
ROWS="$(echo "$PARENT" | jq -r '.popup.items | map(select(startswith("\($ENV.NAME).top."))) | length')"

if [ "$(echo "$PARENT" | jq -r '.popup.drawing')" = "on" ]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi

sketchybar --set ram popup.drawing=off \
           --set cpu popup.drawing=off \
           --set "$NAME" popup.drawing=on \
           --set "$NAME.header" label="$(echo "$PARENT" | jq -r '.label.value')" \
                                label.color="$(echo "$PARENT" | jq -r '.label.color')"

if [ "$SORT" = "cpu" ]; then
  STATS="$(top -l 2 -s 1 -o cpu -n $((ROWS + 1)) -stats pid,cpu,command | awk '$3 != "top"' | tail -$ROWS)"
else
  STATS="$(top -l 1 -o mem -n $ROWS -stats pid,mem,command | tail -$ROWS)"
fi

format() {
  case "$1" in
    *G) awk -v value="${1%G}" 'BEGIN { printf "%.1f GB", value }' ;;
    *M) awk -v value="${1%M}" 'BEGIN { if (value >= 1024) printf "%.1f GB", value / 1024; else printf "%d MB", value }' ;;
    *K) echo "<1 MB" ;;
    *) awk -v value="$1" 'BEGIN { printf "%d%%", value + 0.5 }' ;;
  esac
}

process_image() {
  case "$1" in
    *.app/*)
      APP="$(echo "$1" | sed 's#\.app/.*#.app#')"
      echo "app.$(defaults read "$APP/Contents/Info" CFBundleIdentifier)"
      ;;
    /System/* | /usr/* | /Library/* | "") echo "$CONFIG_DIR/icons/process_system.png" ;;
    *) echo "$CONFIG_DIR/icons/process_cli.png" ;;
  esac
}

ARGS=()
INDEX=1
while read -r PID VALUE COMMAND; do
  EXECUTABLE="$(ps -o comm= -p "$PID")"
  PROCESS="$(basename "$EXECUTABLE")"
  PROCESS="${PROCESS:0:26}"
  ARGS+=(--set "$NAME.top.$INDEX" icon="${PROCESS:-$COMMAND}" label="$(format "${VALUE%[+-]}")" \
                                  background.image="$(process_image "$EXECUTABLE")")
  INDEX=$((INDEX + 1))
done <<< "$STATS"

sketchybar "${ARGS[@]}"
