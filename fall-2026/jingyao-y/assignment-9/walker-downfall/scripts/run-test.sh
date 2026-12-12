#!/usr/bin/env bash
# scripts/run-test.sh <test-file.gd> <fps|realtime> [timeout-seconds]
# Project path from GODOT_PROJECT (default: the repository root, "."), so the
# same script runs the game, teach/starter and teach/solution:
#   ./scripts/run-test.sh test_guards.gd 60
#   GODOT_PROJECT=teach/solution ./scripts/run-test.sh ex1_activation.gd 60
# The A9 course wrapper, adapted to this repository as A7's was: the game is
# the repository root, and Godot is not on PATH here, so GODOT defaults to the
# console build five folders above the project (D:\CSYE 7370). Logs keep A7's
# names for the game (logs/<test>_<tag>.log) and add the project's folder name
# for the teaching projects (logs/starter_<test>_<tag>.log). TEST_TIMEOUT is
# still honoured when the third argument is absent.
set -o pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-$(cd ../../../../.. && pwd)/Godot_v4.7.2-stable_win64_console.exe}"
project="${GODOT_PROJECT:-.}"
mkdir -p logs
if [ "$2" = "realtime" ]; then
	fps_args=(); tag="realtime"
else
	fps_args=(--fixed-fps "$2"); tag="${2}fps"
fi
if [ "$project" = "." ]; then prefix=""; else prefix="$(basename "$project")_"; fi
log="logs/${prefix}$(basename "$1" .gd)_${tag}.log"
timeout "${3:-${TEST_TIMEOUT:-120}}" "$GODOT" --headless "${fps_args[@]}" --path "$project" --script "res://tests/$1" 2>&1 | tee "$log"
status=$?
if grep -qE "SHADER ERROR|SCRIPT ERROR|Failed loading resource" "$log"; then status=1; fi
exit $status
