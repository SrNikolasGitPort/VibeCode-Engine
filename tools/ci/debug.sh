#!/bin/bash
# Reports where the size goes and runs the Linux build under a debugger.
set -u

sudo apt-get update -qq && sudo apt-get install -y -qq gdb xvfb xdotool ffmpeg pulseaudio libvlc-dev libvlccore-dev > /dev/null
export SDL_AUDIODRIVER=pulseaudio
pulseaudio --start --exit-idle-time=-1
pactl load-module module-null-sink > /dev/null
Xvfb :99 -screen 0 1280x720x24 > /dev/null 2>&1 &
export DISPLAY=:99
sleep 3

BIN=$(dirname "$(find linux -name VibeCodeEngine -type f | head -1)")
chmod +x "$BIN/VibeCodeEngine"
MOD="$BIN/mods/smoke"
mkdir -p "$MOD/weeks" "$MOD/data/smoke" "$MOD/songs/smoke"

echo '{"name":"Smoke","description":"CI test mod","runsGlobally":false}' > "$MOD/pack.json"
cat > "$MOD/weeks/smoke.json" <<'JSON'
{"songs":[["Smoke","bf",[137,207,240]]],"weekCharacters":["","bf","gf"],"weekBackground":"stage","weekBefore":"",
"storyName":"Smoke","weekName":"Smoke","startUnlocked":true,"hiddenUntilUnlocked":false,"hideStoryMode":false,"hideFreeplay":false,"difficulties":"Normal"}
JSON
cat > "$MOD/data/smoke/smoke.json" <<'JSON'
{"song":{"song":"Smoke","bpm":120,"speed":1.5,"needsVoices":false,"player1":"bf","player2":"dad","gfVersion":"gf","stage":"stage","events":[],
"notes":[{"sectionNotes":[[500,4,0],[1000,5,0],[1500,6,300]],"mustHitSection":true,"sectionBeats":4},
{"sectionNotes":[[2500,0,0],[3000,1,0]],"mustHitSection":true,"sectionBeats":4}]}}
JSON
cat > "$MOD/data/smoke/script.lua" <<'LUA'
local function log(text)
  local file = io.open('psych_smoke.txt', 'a')
  file:write(text .. '\n')
  file:close()
end

function onCreate() log('onCreate ' .. songName) end
function onCreatePost()
  makeLuaSprite('box', nil, 0, 0)
  makeGraphic('box', 50, 50, 'FFFFFF')
  addLuaSprite('box', true)
  log('sprite ' .. tostring(luaSpriteExists('box')))
  setProperty('cpuControlled', true)
end
function onSongStart() log('onSongStart') end
function goodNoteHit(id, direction, noteType, isSustain) log('goodNoteHit ' .. direction) end
function onBeatHit() if curBeat == 8 then log('beat 8') end end
function onEndSong() log('onEndSong') return Function_Continue end
LUA
ffmpeg -loglevel error -f lavfi -i sine=frequency=220:duration=12 -c:a libvorbis "$MOD/songs/smoke/Inst.ogg"

press() { xdotool keydown "$1"; sleep 0.25; xdotool keyup "$1"; sleep "${2:-1}"; }
dpkg -l | grep -o 'vlc[^ ]*' | tr '\n' ' '; echo
for try in 1 2 3; do
  rm -f "$BIN/psych_smoke.txt"
  (cd "$BIN" && timeout 130 gdb -batch -ex 'catch throw' -ex 'commands' -ex 'bt 14' -ex 'continue' -ex 'end' -ex run -ex bt ./VibeCodeEngine > /tmp/gdb.log 2>&1) &
  RUN=$!
  sleep 40
  press Return 8
  press Down 1
  press Return 8
  press Up 1
  press Return 45
  wait $RUN
  echo "--- backtrace $try"
  if grep -q 'received signal' /tmp/gdb.log; then awk '/^Thread .*hit Catchpoint|^Catchpoint 1 \(exception/{b=""} {b=b"\n"$0} /received signal/{print b; exit}' /tmp/gdb.log | cut -c1-260 | head -60; else echo 'no crash'; fi
  echo "--- lua $try"
  cat "$BIN/psych_smoke.txt" 2>/dev/null || echo '(the script never ran)'
done
pkill Xvfb; pulseaudio --kill
exit 0
