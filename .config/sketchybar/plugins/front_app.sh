#!/bin/bash

sketchybar --set "$NAME" label="${INFO:-$(yabai -m query --windows --window | jq -r '.app')}"
