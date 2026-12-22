extends SceneTree
## A10 persistence (CHANGE-BRIEF section 3 "Tests", the revision's opt-in saving, failure case 1): a full boss fight with
## no save path writes nothing anywhere, and the real user:// folder is untouched by the whole suite.
##   1. The backstop is on: APPDATA moved user:// away from the real folder
##      (%USERPROFILE%/AppData/Roaming/Godot/app_userdata/walker-magic, or REAL_USERDIR from scripts/run-all.sh).
##   2. Nothing has set BestTime.path: it is empty at the start of a session.
##   3. One real "fast" fight (tests/save_fight.gd) to the wolf's DEAD tick, with no path. Before and after it, every file
##      under res:// (except the editor cache .godot/), under user:// (the scratch folder, except Godot's own logs/) and
##      under the real folder is hashed (SHA-256): all three must be identical.
##   4. Whole suite: scripts/run-all.sh hashes the real folder before running anything and passes that list in
##      REAL_USERDIR_MANIFEST; this test runs last and compares the real folder now against it, file by file. It prints
##      the whole list. Run on its own (no manifest), it says so and that check is not counted.
## Note: without the backstop, Godot itself writes logs/godot*.log into the real folder on every run (HANDOFF.md, run 1),
## so the whole-suite comparison holds only with the backstop on.
## Reads only the HUD's visible text, the wolf's ai_state (through the helper), files and their hashes. Sets nothing.
## From fall-2026/zhefan-z/assignment-10/:
##   bash scripts/run-all.sh <out-dir>     # the whole-suite form, last in the run
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_save_isolation.gd 60     # on its own
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.
## Run 4 (CHANGE-BRIEF revision 4, approved): the boss room's fireball interval is doubled, so the fights cast every
## 48 ticks (tests/save_fight.gd, tests/front_door.gd) and the expected times are rewritten: "slow" 282 -> 498 ticks
## (4.70 -> 8.30 s), "fast" 235 -> 451 (3.92 -> 7.52 s). Nothing else in this test changed.
## Run 5 (CHANGE-BRIEF revision 5, approved rewrite): the rock stops fireballs, so both fights are now the "peek"
## recipe (tests/save_fight.gd) and the expected times are rewritten: "slow" 498 -> 775 ticks (8.30 -> 12.92 s),
## "fast" 451 -> 631 (7.52 -> 10.52 s). Nothing else in this test changed.

const Fight := preload("res://tests/save_fight.gd")

var results: Array[Dictionary] = []
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(id: String, passed: bool, observed: Dictionary) -> void:
	results.append({"id": id, "status": "PASS" if passed else "FAIL"})
	if not passed:
		failures += 1
	print("%s %s %s" % ["PASS" if passed else "FAIL", id, JSON.stringify(observed)])


func finish() -> void:
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)


## What differs between two {path: hash} maps: added, removed and changed paths.
func diff(a: Dictionary, b: Dictionary) -> Dictionary:
	var out := {"added": [], "removed": [], "changed": []}
	for k in b:
		if not a.has(k):
			out.added.append(k)
		elif a[k] != b[k]:
			out.changed.append(k)
	for k in a:
		if not b.has(k):
			out.removed.append(k)
	return out


func same(a: Dictionary, b: Dictionary) -> bool:
	var d := diff(a, b)
	return d.added.is_empty() and d.removed.is_empty() and d.changed.is_empty()


func run() -> void:
	var real := Fight.real_user_dir()
	check("backstop-on-user-dir-is-not-the-real-folder", Fight.backstop_on(),
		{"user_dir": OS.get_user_data_dir(), "real": real})
	if not Fight.backstop_on():
		finish()
		return
	check("no-save-path-set-in-a-fresh-session", BestTime.path == "", {"path": BestTime.path})

	var res_before := Fight.hashes("res://", [".godot"])
	var user_before := Fight.hashes("user://", ["logs"])
	var real_before := Fight.hashes(real)
	var a: Dictionary = await Fight.new(self).fight("fast")
	var res_after := Fight.hashes("res://", [".godot"])
	var user_after := Fight.hashes("user://", ["logs"])
	var real_after := Fight.hashes(real)
	check("a-full-fight-with-no-path-reaches-dead-and-shows-only-the-time", a.dead_tick > 0
		and a.message == "THE GREAT WOLF FALLS" and a.sub == "Time 10.52 s\nR to fight again" and a.warning_at_end == "",
		{"dead_tick": a.dead_tick, "hud": a.sub})
	check("the-fight-wrote-nothing-under-res", same(res_before, res_after),
		{"files": res_after.size(), "diff": diff(res_before, res_after)})
	check("the-fight-wrote-nothing-under-user-scratch-except-godots-logs", same(user_before, user_after),
		{"files": user_after.size(), "diff": diff(user_before, user_after)})
	check("the-fight-wrote-nothing-in-the-real-folder", same(real_before, real_after),
		{"files": real_after.size(), "diff": diff(real_before, real_after)})

	var manifest := OS.get_environment("REAL_USERDIR_MANIFEST")
	if manifest.is_empty():
		print("NOTE whole-suite comparison not run: REAL_USERDIR_MANIFEST is not set (run alone)")
	else:
		# sha256sum lines: "<hash>  ./<relative path>", or "<hash> *./<relative path>" where it reads in binary mode
		# (Git Bash on Windows does). Any line that is neither is counted, and the check fails on it.
		var suite_before := {}
		var unparsed := 0
		for line in FileAccess.get_file_as_string(manifest).split("\n", false):
			var l := line.strip_edges()
			if l.length() > 67 and l[64] == " " and (l[65] == " " or l[65] == "*"):
				suite_before[l.substr(66).trim_prefix("./")] = l.substr(0, 64).to_lower()
			else:
				unparsed += 1
		check("real-user-dir-byte-identical-before-and-after-the-whole-suite", not suite_before.is_empty()
			and unparsed == 0 and same(suite_before, real_after), {"manifest": manifest, "unparsed_lines": unparsed,
			"files_before": suite_before.size(),
			"files_now": real_after.size(), "diff": diff(suite_before, real_after)})
	var names := real_after.keys()
	names.sort()
	print("REAL-USERDIR %s (%d files, SHA-256)" % [real, names.size()])
	for n in names:
		print("REAL %s %s" % [real_after[n], n])
	finish()
