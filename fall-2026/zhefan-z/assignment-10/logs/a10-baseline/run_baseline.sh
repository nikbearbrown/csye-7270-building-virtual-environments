#!/usr/bin/env bash
# A10 baseline: the 43 game runs and the 6 teach checks through scripts/run-test.sh.
# Run from fall-2026/zhefan-z/assignment-10/. Copies each wrapper log into logs/a10-baseline/.
out=logs/a10-baseline
sum=$out/SUMMARY.txt
mkdir -p "$out"
echo "# A10 baseline $(date -Iseconds) at $(git rev-parse --short HEAD) plus the path update: test, rate, wrapper exit, last summary line, wrapper error lines." > "$sum"
run() { # project test rate [timeout]
	local proj=$1 t=$2 r=$3 to=${4:-}
	GODOT_PROJECT=$proj ./scripts/run-test.sh "$t" "$r" $to > /dev/null 2>&1
	local st=$?
	local log="logs/$(basename "$proj")_$(basename "$t" .gd)_${r}fps.log"
	cp "$log" "$out/"
	local last; last=$(grep -E "checks / [0-9]+ failures" "$log" | tail -1)
	local errs; errs=$(grep -cE "SHADER ERROR|SCRIPT ERROR|Failed loading resource|Failed to load resource|Parse Error" "$log")
	echo "$(basename "$proj") $(basename "$t" .gd) $r exit=$st | $last | wrapper_error_lines=$errs" >> "$sum"
}
G=walker-magic-zhefan
for t in test_a3_assets test_audio test_cast test_flow test_player test_sound_triggers test_wolf test_materials \
	test_fireball_impact_config test_fireball_trail_config test_clip_run test_clip_lunge test_clip_flicker \
	test_anim_structure test_boss_structure test_boss_entry; do
	run $G $t.gd 60
done
for t in test_hurt_tint test_fireball_impact test_fireball_trail test_pin_behaviour test_afterimage \
	test_state_transitions test_boss_rules test_boss_debug test_anim_edges; do
	for r in 30 60 144; do
		if [ $t = test_anim_edges ]; then run $G $t.gd $r 300; else run $G $t.gd $r; fi
	done
done
for p in teach/solution teach/starter; do
	for t in ex1_sequence ex2_selector ex3_condition; do run $p $t.gd 60; done
done
echo "# done $(date -Iseconds)" >> "$sum"
