#!/bin/bash
mkdir -p shots
export DISPLAY=:99
Xvfb :99 -screen 0 1280x720x24 +extension GLX +render &
sleep 3
glxinfo -B > shots/glxinfo.txt 2>&1
bin=export/release/linux/bin

probe() {
  local name=$1
  shift
  (cd $bin && exec env "$@" ./VibeCodeEngine > "../../../../shots/$name.log" 2>&1) &
  sleep 40
  xdotool search --name "" getwindowname %@ > "shots/$name-windows.txt" 2>&1
  import -window root -resize 640x360 "shots/$name-x11.png"
  xdotool keydown F3; sleep 0.3; xdotool keyup F3; sleep 3
  latest=$(ls -t $bin/screenshots/*.png 2>/dev/null | head -1)
  [ -n "$latest" ] && cp "$latest" "shots/$name-game.png" && rm -f $bin/screenshots/*.png
  pkill -f VibeCodeEngine
  sleep 3
}

probe plain FOO=1
probe override MESA_GL_VERSION_OVERRIDE=3.3 MESA_GLSL_VERSION_OVERRIDE=330
probe gles SDL_OPENGL_ES_DRIVER=1 SDL_VIDEO_X11_FORCE_EGL=1
true
