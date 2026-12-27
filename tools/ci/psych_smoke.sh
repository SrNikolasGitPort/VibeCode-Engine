#!/bin/bash
# Plays a tiny Psych Engine mod and checks that its Lua script ran.
set -u
BIN="$1"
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

export SDL_AUDIODRIVER=pulseaudio
pulseaudio --start --exit-idle-time=-1
pactl load-module module-null-sink > /dev/null
Xvfb :99 -screen 0 1280x720x24 > /dev/null 2>&1 &
XVFB=$!
trap 'kill $XVFB; pkill -9 VibeCodeEngine; pulseaudio --kill' EXIT
export DISPLAY=:99
sleep 3

(cd "$BIN" && ./VibeCodeEngine > "$GITHUB_WORKSPACE/game.log" 2>&1) &
press() { xdotool keydown "$1"; sleep 0.25; xdotool keyup "$1"; sleep "${2:-1}"; }
# The logs are the only thing that can be read back, so screenshots go in them.
shot() { ffmpeg -loglevel error -y -f x11grab -video_size 1280x720 -i :99 -frames:v 1 -vf scale=640:-1 -q:v 7 "shot_$1.jpg"; }

sleep 3
shot boot
sleep 37
press Return 8   # title
shot menu
press Right 1    # main menu: freeplay
press Return 8
shot freeplay
press Up 1       # the mod song is the last row
press Return 15
shot song
sleep 30

cp "$BIN/psych_smoke.txt" first.txt 2>/dev/null
# Second run: the 21 key mod is the very last row.
pkill -9 VibeCodeEngine; sleep 3
rm -f "$BIN/psych_smoke.txt"
# The same song with 21 keys, played by the last mod in the list.
EK="$BIN/mods/zz21k"
cp -r "$MOD" "$EK"
echo '{"name":"ZZ 21K","description":"CI test mod","runsGlobally":false}' > "$EK/pack.json"
sed -i 's/"Smoke"/"Wide"/g' "$EK/weeks/smoke.json"
mv "$EK/weeks/smoke.json" "$EK/weeks/wide.json"
mv "$EK/data/smoke" "$EK/data/wide"
mv "$EK/songs/smoke" "$EK/songs/wide"
mv "$EK/data/wide/smoke.json" "$EK/data/wide/wide.json"
sed -i 's/"song":"Smoke"/"song":"Wide","keyCount":21/; s/\[500,4,0\],\[1000,5,0\],\[1500,6,300\]/[500,0,0],[1000,10,0],[1500,20,300]/; s/\[2500,0,0\],\[3000,1,0\]/[2500,21,0],[3000,41,0]/' "$EK/data/wide/wide.json"

(cd "$BIN" && ./VibeCodeEngine > "$GITHUB_WORKSPACE/game21.log" 2>&1) &
sleep 40
press Return 8
press Right 1
press Return 8
press Up 1
press Return 45
cp "$BIN/psych_smoke.txt" second.txt 2>/dev/null

# Third run: a Codename Engine mod, converted by the game itself.
CNE="$BIN/mods/zzz"
mkdir -p "$CNE/songs/tiny/charts" "$CNE/songs/tiny/song" "$CNE.imported/data/tiny"
echo '{"bpm":120}' > "$CNE/songs/tiny/meta.json"
echo '{"stage":"stage","scrollSpeed":1.5,"noteTypes":[],"events":[{"time":0,"name":"Camera Movement","params":[1]}],"strumLines":[{"type":0,"characters":["dad"],"notes":[{"time":2500,"id":0,"sLen":0}]},{"type":1,"characters":["bf"],"notes":[{"time":500,"id":0,"sLen":0},{"time":1500,"id":3,"sLen":0}]}]}' > "$CNE/songs/tiny/charts/normal.json"
cp "$MOD/songs/smoke/Inst.ogg" "$CNE/songs/tiny/song/Inst.ogg"
sed "s/psych_smoke.txt/codename_smoke.txt/" "$MOD/data/smoke/script.lua" > "$CNE.imported/data/tiny/script.lua"
pkill -9 VibeCodeEngine; sleep 3
(cd "$BIN" && ./VibeCodeEngine > "$GITHUB_WORKSPACE/gamecne.log" 2>&1) &
sleep 40
press Return 8
press Right 1
press Return 8
press Up 1
press Return 45
grep -a 'IMPORT' gamecne.log

# Last run: a look at the Mods menu.
pkill -9 VibeCodeEngine; sleep 3
(cd "$BIN" && ./VibeCodeEngine > "$GITHUB_WORKSPACE/gamemods.log" 2>&1) &
sleep 25
press Return 6
press Right 1
press Down 1
press Return 6
shot mods
for image in shot_*.jpg; do
  echo "SHOT $image $(base64 -w0 "$image")"
done
cp "$BIN/codename_smoke.txt" third.txt 2>/dev/null

echo '--- game log (21K)'
grep -v '^\s*$' game21.log | tail -40
echo '--- game log'
grep -v '^\s*$' game.log | tail -120
echo '--- lua'
cat first.txt 2>/dev/null || echo '(the script never ran)'
echo '--- lua 21K'
cat second.txt 2>/dev/null || echo '(the script never ran)'
echo '--- lua Codename'
cat third.txt 2>/dev/null || echo '(the script never ran)'

# Lane 20 only exists with 21 keys.
grep -q 'goodNoteHit' first.txt && grep -q 'goodNoteHit 20' second.txt && grep -q 'goodNoteHit 3' third.txt
