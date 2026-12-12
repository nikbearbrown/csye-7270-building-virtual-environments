extends SceneTree
## A10 persistence (CHANGE-BRIEF section 3, failure case 2): save twice, read back, the temporary file gone.
## Real boss fights through the game loop (tests/save_fight.gd: "slow" falls on tick 775, "fast" on tick 631), with the
## save path set by the test to user://a10-save-tests/roundtrip/best_time.json, inside the backstop's scratch folder.
##   1. no file: "slow" saves 775;
##   2. "fast" beats it: 631 is renamed over the existing file (the Windows case);
##   3. "slow" again does not beat it: the file is unchanged;
##   4. the test writes a valid file with best 100; "slow" shows Best 1.67 s, read back from disk, and saves nothing.
## Reads only: the HUD's visible text, the wolf's ai_state (through the helper) and the save file at the test's path.
## Sets only BestTime.path, the property the save code reads. Never calls the save code.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_save_roundtrip.gd 60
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
	BestTime.path = ""
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)


func run() -> void:
	check("backstop-on-user-dir-is-not-the-real-folder", Fight.backstop_on(),
		{"user_dir": OS.get_user_data_dir(), "real": Fight.real_user_dir()})
	if not Fight.backstop_on():
		finish()
		return
	var dir := Fight.scratch("roundtrip")
	var p := dir + "/best_time.json"
	var tmp := p + ".tmp"
	BestTime.path = p
	var f := Fight.new(self)

	var a: Dictionary = await f.fight("slow")
	check("first-fight-saves-its-time", a.dead_tick > 0 and Fight.parsed(p) == {"version": 1, "best_ticks": a.dead_tick}
		and not FileAccess.file_exists(tmp) and a.sub.begins_with("Time 12.92 s   Best 12.92 s   NEW BEST"),
		{"dead_tick": a.dead_tick, "file": Fight.text_of(p), "tmp": FileAccess.file_exists(tmp), "hud": a.sub})
	check("file-format-version-first-whole-ticks", Fight.text_of(p) == '{"version":1,"best_ticks":%d}' % a.dead_tick,
		{"file": Fight.text_of(p)})

	var b: Dictionary = await f.fight("fast")
	check("a-faster-fight-renames-over-the-existing-file", b.dead_tick > 0 and b.dead_tick < a.dead_tick
		and Fight.parsed(p) == {"version": 1, "best_ticks": b.dead_tick} and not FileAccess.file_exists(tmp)
		and b.sub.begins_with("Time 10.52 s   Best 10.52 s   NEW BEST"),
		{"dead_tick": b.dead_tick, "file": Fight.text_of(p), "tmp": FileAccess.file_exists(tmp), "hud": b.sub})
	var files: Array = Array(DirAccess.get_files_at(dir))
	check("only-best-time-json-in-the-folder", files == ["best_time.json"], {"files": files})

	var before := Fight.text_of(p)
	var c: Dictionary = await f.fight("slow")
	check("a-slower-fight-saves-nothing", Fight.text_of(p) == before and not FileAccess.file_exists(tmp)
		and c.sub.begins_with("Time 12.92 s   Best 10.52 s\n") and not c.sub.contains("NEW BEST"),
		{"file": Fight.text_of(p), "hud": c.sub})

	Fight.put(p, '{"version": 1, "best_ticks": 100}')
	var written := Fight.text_of(p)
	var d: Dictionary = await f.fight("slow")
	check("read-back-from-disk-best-1-67-s", d.sub.begins_with("Time 12.92 s   Best 1.67 s\n")
		and Fight.text_of(p) == written and not FileAccess.file_exists(tmp) and d.warning_at_start == "",
		{"hud": d.sub, "file": Fight.text_of(p), "warning": d.warning_at_start})
	finish()
