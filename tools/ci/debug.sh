#!/bin/bash
# Reports where the size goes and runs the Linux build under a debugger.
set -u

sudo apt-get update -qq && sudo apt-get install -y -qq gdb xvfb pulseaudio libvlc5 vlc-plugin-base > /dev/null
export SDL_AUDIODRIVER=pulseaudio
pulseaudio --start --exit-idle-time=-1
pactl load-module module-null-sink > /dev/null
Xvfb :99 -screen 0 1280x720x24 > /dev/null 2>&1 &
export DISPLAY=:99
sleep 3

BIN=$(dirname "$(find linux -name VibeCodeEngine -type f | head -1)")
chmod +x "$BIN/VibeCodeEngine"
echo '--- backtrace'
(cd "$BIN" && LD_LIBRARY_PATH=. timeout 150 gdb -batch -ex run -ex bt ./VibeCodeEngine 2>&1) | grep -v 'PRELOADER\|New Thread\|Thread 0x' | cut -c1-260 | tail -90
pkill Xvfb; pulseaudio --kill
exit 0
