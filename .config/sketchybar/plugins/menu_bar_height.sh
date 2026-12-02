#!/bin/bash

HEIGHT="$(osascript -l JavaScript -e '
  ObjC.import("AppKit")
  const screens = $.NSScreen.screens
  const all = Array.from({ length: screens.count }, (_, i) => screens.objectAtIndex(i))
  const isBuiltIn = (screen) => $.CGDisplayIsBuiltin(screen.deviceDescription.objectForKey("NSScreenNumber").intValue)
  const screen = all.find((s) => !isBuiltIn(s)) ?? all[0]
  Math.round(screen.frame.origin.y + screen.frame.size.height - screen.visibleFrame.origin.y - screen.visibleFrame.size.height)
')"

sketchybar --bar height="$HEIGHT" \
           --set click_catcher background.height="$HEIGHT"
