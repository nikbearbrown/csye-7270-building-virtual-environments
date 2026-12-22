#!/usr/bin/env bash
cp <film-work>/a10/capture-tools/a10_capture.gd <film-work>/a10/walk-game/godot/film_capture/
cd <film-work>/a10/walk-game/godot
timeout 120 <godot-dir>/Godot_v4.7.2-stable_win64_console.exe --headless --path . --check-only --script res://film_capture/a10_capture.gd 2>&1 | grep -i "error" | grep -v "BUG: Unref\|resources still" | head
