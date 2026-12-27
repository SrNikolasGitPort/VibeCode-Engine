#!/bin/bash
# Builds two sample mods out of the other engines' own content and converts them.
set -e
WORK=$(mktemp -d)
git clone -q --depth 1 https://github.com/Leather128/LeatherEngine "$WORK/le"
git clone -q --depth 1 https://github.com/CodenameCrew/CodenameEngine "$WORK/cne"

mkdir -p "$WORK/mods/leather" "$WORK/mods/codename"
cp -r "$WORK/le/assets/preload/data" "$WORK/le/assets/songs" "$WORK/le/assets/shared" "$WORK/le/assets/stages" "$WORK/mods/leather/"
cp -r "$WORK/le/assets/preload/images" "$WORK/mods/leather/"
cp -r "$WORK/cne/assets/data" "$WORK/cne/assets/songs" "$WORK/cne/assets/images" "$WORK/mods/codename/"

haxe -cp converters -cp tools/ci --run ConvertTest "$WORK/mods"
