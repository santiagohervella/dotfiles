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
  SAMPLE="$(top -l 2 -s 1 -stats pid,cpu | awk '/^PID/ { block++; next } block == 2')"
else
  SAMPLE="$(top -l 1 -stats pid,mem | awk '/^PID/ { block++; next } block == 1')"
fi

TOP="$(awk -v sort="$SORT" '
  function megabytes(size) {
    sub(/[+-]$/, "", size)
    if (size ~ /G$/) return size * 1024
    if (size ~ /M$/) return size + 0
    if (size ~ /K$/) return size / 1024
    return size / 1048576
  }
  FNR == NR { pid = $1; sub(/^ *[0-9]+ +/, ""); path[pid] = $0; next }
  path[$1] != "" {
    executable = path[$1]
    if (executable !~ /^\//) sub(/ .*/, "", executable)
    sub(/^-/, "", executable)
    if (match(executable, /\.app\//)) executable = substr(executable, 1, RSTART + 3)
    name = executable
    sub(/.*\//, "", name)
    sub(/\.app$/, "", name)
    total[name] += sort == "cpu" ? $2 : megabytes($2)
    count[name]++
    image[name] = executable
  }
  END { for (name in total) printf "%s\t%d\t%s\t%s\n", total[name], count[name], name, image[name] }
' <(ps -axo pid=,comm=) <(echo "$SAMPLE") | sort -t $'\t' -k1,1 -rn | head -"$ROWS")"

format() {
  if [ "$SORT" = "cpu" ]; then
    awk -v value="$1" 'BEGIN { printf "%d%%", value + 0.5 }'
  else
    awk -v value="$1" 'BEGIN { if (value >= 1024) printf "%.1f GB", value / 1024; else if (value >= 1) printf "%d MB", value; else print "<1 MB" }'
  fi
}

process_image() {
  case "$1" in
    *.app) echo "app.$(defaults read "$1/Contents/Info" CFBundleIdentifier)" ;;
    /System/* | /usr/* | /Library/* | "") echo "$CONFIG_DIR/icons/process_system.png" ;;
    *) echo "$CONFIG_DIR/icons/process_cli.png" ;;
  esac
}

ARGS=()
INDEX=1
while IFS=$'\t' read -r VALUE COUNT PROCESS EXECUTABLE; do
  [ "$COUNT" -gt 1 ] && PROCESS="${PROCESS:0:21} ($COUNT)" || PROCESS="${PROCESS:0:26}"
  ARGS+=(--set "$NAME.top.$INDEX" icon="$PROCESS" label="$(format "$VALUE")" \
                                  background.image="$(process_image "$EXECUTABLE")")
  INDEX=$((INDEX + 1))
done <<< "$TOP"

sketchybar "${ARGS[@]}"
