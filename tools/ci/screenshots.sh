#!/bin/bash
mkdir -p shots
export DISPLAY=:99
Xvfb :99 -screen 0 1280x720x24 +extension GLX +render &
sleep 3
openbox & sleep 2
bin=export/release/linux/bin

(glxgears > /dev/null 2>&1) & sleep 3
import -window root -resize 320x180 shots/control-glxgears.png
pkill glxgears

probe() {
  local name=$1
  shift
  rm -f $bin/screenshots/*.png
  (cd $bin && exec env "$@" ./VibeCodeEngine > "../../../../shots/$name.log" 2>&1) &
  for t in 1 2 3 5 8; do
    sleep 1
    import -window root -resize 320x180 "shots/$name-early$t.png"
  done
  sleep 25
  for window in $(xdotool search --name VibeCode); do xdotool windowactivate --sync $window; done
  sleep 3
  import -window root -resize 640x360 "shots/$name-x11.png"
  xdotool keydown Return; sleep 0.2; xdotool keyup Return; sleep 6
  import -window root -resize 640x360 "shots/$name-after.png"
  pkill -f VibeCodeEngine
  sleep 3
}

probe plain FOO=1
probe nodri LIBGL_DRI3_DISABLE=1 vblank_mode=0
true
