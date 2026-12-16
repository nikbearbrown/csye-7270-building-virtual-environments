#!/usr/bin/env bash
# scripts/run-all.sh <out-dir> — every suite at its rates, the audit and the six teach checks, through
# scripts/run-test.sh, with the save-test backstop on (APPDATA=E:/7270/scratch-appdata, CLAUDE.md "Save tests").
# Run from fall-2026/zhefan-z/assignment-10/ in Git Bash. Copies each wrapper log into <out-dir>, writes
# <out-dir>/SUMMARY.txt (one line per run) and the real user:// folder's file list with SHA-256 before and after
# (<out-dir>/real-userdir-{before,after}.txt). test_save_isolation.gd, run last, compares against the "before" list
# through REAL_USERDIR_MANIFEST. The wrapper also overwrites the committed logs/<project>_<test>_<rate>.log; restore
# those with git afterwards if they should stay as committed.
set -u
out=${1:?usage: scripts/run-all.sh <out-dir>}
mkdir -p "$out" E:/7270/scratch-appdata
export APPDATA=E:/7270/scratch-appdata
real_dir="$(cygpath -u "$USERPROFILE")/AppData/Roaming/Godot/app_userdata/walker-magic"
export REAL_USERDIR="$(cygpath -m "$real_dir")"
manifest() { (cd "$real_dir" 2>/dev/null && find . -type f -print0 | sort -z | xargs -0 -r sha256sum) ; }
manifest > "$out/real-userdir-before.txt"
export REAL_USERDIR_MANIFEST="$(cd "$out" && pwd -W)/real-userdir-before.txt"
sum=$out/SUMMARY.txt
echo "# $(date -Iseconds) at $(git rev-parse --short HEAD)$(git diff --quiet HEAD -- . || echo ' plus uncommitted changes'); APPDATA=$APPDATA: test, rate, wrapper exit, last summary line, wrapper error lines." > "$sum"
run() { # project test rate [timeout]
	local proj=$1 t=$2 r=$3 to=${4:-}
	GODOT_PROJECT=$proj ./scripts/run-test.sh "$t" "$r" $to > /dev/null 2>&1
	local st=$?
	local log="logs/$(basename "$proj")_$(basename "$t" .gd)_${r}fps.log"
	cp "$log" "$out/"
	local last; last=$(grep -E "checks / [0-9]+ failures|AUDIT DONE" "$log" | tail -1)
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
	test_state_transitions test_boss_rules test_boss_debug test_anim_edges test_boss_pause test_boss_hysteresis \
	test_boss_rock_sight test_boss_cooldown test_rock_hiding test_dash test_move_feedback test_tips_card; do
	[ -f "$G/tests/$t.gd" ] || continue
	for r in 30 60 144; do
		if [ $t = test_anim_edges ]; then run $G $t.gd $r 300; else run $G $t.gd $r; fi
	done
done
# A10 run 3: the save tests, then the front door (title, menus, story scenes, end screen, gallery, a whole session).
for t in test_save_roundtrip test_save_missing test_save_corrupt test_save_newer test_save_unwritable \
	test_save_pause_time test_title_menu test_pause_menu test_story_scenes test_end_screen test_gallery test_session; do
	[ -f "$G/tests/$t.gd" ] && run $G $t.gd 60
done
run $G ../audit/audit_hide_after_hit.gd 60
# A10 run 4: hiding behind the rock and shooting as fast as the game allows (the doubled boss-room interval).
if [ -f "$G/audit/audit_hide_and_shoot.gd" ]; then
	for r in 30 60 144; do run $G ../audit/audit_hide_and_shoot.gd $r; done
fi
for p in teach/solution teach/starter; do
	for t in ex1_sequence ex2_selector ex3_condition; do run $p $t.gd 60; done
done
# Last: it compares the real user:// folder against the list taken before everything above.
[ -f "$G/tests/test_save_isolation.gd" ] && run $G test_save_isolation.gd 60
manifest > "$out/real-userdir-after.txt"
if cmp -s "$out/real-userdir-before.txt" "$out/real-userdir-after.txt"; then
	echo "# real user:// ($REAL_USERDIR): $(wc -l < "$out/real-userdir-after.txt") files, byte-identical before and after" >> "$sum"
else
	echo "# real user:// ($REAL_USERDIR): CHANGED; see real-userdir-{before,after}.txt" >> "$sum"
fi
echo "# done $(date -Iseconds)" >> "$sum"
