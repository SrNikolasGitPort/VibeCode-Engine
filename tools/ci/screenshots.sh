#!/bin/bash
# Opens the game in a virtual display and walks through the menus.
mkdir -p shots
export DISPLAY=:99
Xvfb :99 -screen 0 1280x720x24 &
sleep 3
(cd export/release/linux/bin && ./VibeCodeEngine > ../../../../shots/game.log 2>&1) &
sleep 45

bin=export/release/linux/bin
shot() {
  press F3
  sleep 2
  latest=$(ls -t "$bin"/screenshots/*.png 2>/dev/null | head -1)
  [ -n "$latest" ] && convert "$latest" -resize 640x360 "shots/$1.png"
}
press() {
  for key in "$@"; do
    xdotool keydown "$key"
    sleep 0.2
    xdotool keyup "$key"
    sleep 1.2
  done
}

window=$(xdotool search --name VibeCode | head -1)
[ -n "$window" ] && xdotool windowfocus "$window"

shot 01-start
press Return
sleep 6
shot 02-next
press Return
sleep 6
shot 03-next
press Down
sleep 1
shot 04-menu
press Return
sleep 6
shot 05-freeplay
press Down Down
shot 06-freeplay-scroll
press Return
sleep 25
shot 07-song
sleep 8
shot 08-song
press Return
sleep 3
shot 09-pause
press Down Down
press Return
sleep 6
shot 10-back
pkill -f VibeCodeEngine
true
