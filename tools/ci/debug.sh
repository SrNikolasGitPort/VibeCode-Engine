#!/bin/bash
# Reports where the size goes and runs the Linux build under a debugger.
set -u

echo '--- android files'
find android -type f -printf '%s %p\n' | sort -rn | head -10
APK=$(find android -name '*.apk' | head -1)
echo '--- apk by folder (MB packed)'
unzip -v "$APK" | awk 'NF>=8 && $3 ~ /^[0-9]+$/ {n=split($8,p,"/"); k=p[1]; for(i=2;i<=4&&i<n;i++) k=k"/"p[i]; s[k]+=$3} END {for(k in s) if(s[k]>3000000) printf "%.0f %s\n", s[k]/1048576, k}' | sort -rn | head -45
echo '--- apk by extension (MB packed)'
unzip -v "$APK" | awk 'NF>=8 && $3 ~ /^[0-9]+$/ {n=split($8,p,"."); s[p[n]]+=$3} END {for(k in s) if(s[k]>1000000) printf "%.0f %s\n", s[k]/1048576, k}' | sort -rn
echo '--- apk biggest files'
unzip -v "$APK" | awk 'NF>=8 && $3 ~ /^[0-9]+$/ {printf "%.1f %s\n", $3/1048576, $8}' | sort -rn | head -30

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
(cd "$BIN" && LD_LIBRARY_PATH=. timeout 150 gdb -batch -ex 'catch throw' -ex run -ex bt -ex c -ex bt -ex c -ex bt ./VibeCodeEngine 2>&1) | grep -v 'PRELOADER\|New Thread\|Thread 0x' | cut -c1-260 | tail -90
pkill Xvfb; pulseaudio --kill
exit 0
