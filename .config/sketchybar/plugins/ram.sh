#!/bin/bash

PRESSURE="$((100 - $(sysctl -n kern.memorystatus_level)))"

case "$(sysctl -n kern.memorystatus_vm_pressure_level)" in
  4) COLOR=0xffff453a ;;
  2) COLOR=0xffffd60a ;;
  *) COLOR=0xffffffff ;;
esac

sketchybar --set "$NAME" label="${PRESSURE}%" label.color=$COLOR icon.color=$COLOR
