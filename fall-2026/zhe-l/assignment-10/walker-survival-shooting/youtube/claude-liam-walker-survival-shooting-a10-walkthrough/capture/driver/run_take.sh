#!/usr/bin/env bash
# run_take.sh <take> <appdata-name> [movie]  — one scripted-input take from the isolated copy.
# APPDATA points at a10/appdata/<appdata-name>, so the game's user://save is there, never in the real AppData.
W=<film-work>/a10
WW=<film-work>/a10
G="<godot-dir>/Godot_v4.7.2-stable_win64_console.exe"
take=$1; app=$2; movie=$3
mkdir -p $W/appdata/$app $W/logs/$take
cp $W/capture-tools/a10_capture.gd $W/walk-game/godot/film_capture/a10_capture.gd
cp $W/capture-tools/override.cfg $W/walk-game/godot/override.cfg
cd $W/walk-game/godot
args=(--fixed-fps 30 --language en --path .)
if [ -n "$SCENE" ]; then args+=("$SCENE"); fi
if [ "$movie" = "movie" ]; then rm -rf $W/captures/$take; mkdir -p $W/captures/$take; args+=(--write-movie "$WW/captures/$take/frame.png"); fi
APPDATA="$WW/appdata/$app" A10_CAPTURE_LOG_DIR="$WW/logs/$take" timeout ${TAKE_TIMEOUT:-7200} "$G" "${args[@]}" -- take=$take $EXTRA > $W/logs/$take/godot.txt 2>&1
echo "$take exit=$?"
