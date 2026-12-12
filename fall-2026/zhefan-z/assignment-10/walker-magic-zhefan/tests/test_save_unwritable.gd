extends SceneTree
## A10 persistence (CHANGE-BRIEF section 3, "Unwritable"): when the save cannot be written, the game warns, keeps the new
## best in memory for this session and stays playable.
##   read-only-file: a valid best_time.json (best 9999 ticks) with the read-only attribute set by the test. The temporary
##     file can be written, the rename over the read-only file fails (as measured on this machine in run 2).
##   folder-is-a-file: the save path's folder is a plain file, so nothing can be created in it.
## Three real fights in each case (tests/save_fight.gd): "slow" (775, a new best but not saved), "fast" (631, better, not
## saved), "slow" again (not better than the 631 kept in memory). Scratch folder user://a10-save-tests/unwritable/ (the
## backstop's); the read-only attribute is cleared at the end.
## Reads only the HUD's visible text, the wolf's ai_state (through the helper) and the files at the test's path. Sets only
## BestTime.path. Never calls the save code.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_save_unwritable.gd 60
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


func three_fights(f: Object) -> Array:
	var out := []
	for recipe in ["slow", "fast", "slow"]:
		out.append(await f.fight(recipe))
	return out


func run() -> void:
	check("backstop-on-user-dir-is-not-the-real-folder", Fight.backstop_on(),
		{"user_dir": OS.get_user_data_dir(), "real": Fight.real_user_dir()})
	if not Fight.backstop_on():
		finish()
		return
	var dir := Fight.scratch("unwritable")
	var f := Fight.new(self)

	# Read-only file.
	DirAccess.make_dir_recursive_absolute(dir + "/read-only-file")
	var p := dir + "/read-only-file/best_time.json"
	Fight.put(p, '{"version": 1, "best_ticks": 9999}')
	FileAccess.set_read_only_attribute(p, true)
	var sha := FileAccess.get_sha256(p)
	BestTime.path = p
	var r: Array = await three_fights(f)
	FileAccess.set_read_only_attribute(p, false)
	var files: Array = Array(DirAccess.get_files_at(dir + "/read-only-file"))
	check("read-only-file-not-changed-no-tmp-left", FileAccess.get_sha256(p) == sha and files == ["best_time.json"],
		{"file": Fight.text_of(p), "files": files})
	check("read-only-file-warns-and-stays-playable", r.all(func(x: Dictionary) -> bool:
		return x.dead_tick > 0 and x.message == "THE GREAT WOLF FALLS") and r[0].warning_at_end.contains("Cannot save"),
		{"warning_after_first_fight": r[0].warning_at_end, "messages": r.map(func(x: Dictionary) -> String: return x.message)})
	check("read-only-file-new-bests-kept-in-memory", r[0].sub.begins_with("Time 12.92 s   Best 12.92 s   NEW BEST (not saved)")
		and r[1].sub.begins_with("Time 10.52 s   Best 10.52 s   NEW BEST (not saved)")
		and r[2].sub.begins_with("Time 12.92 s   Best 10.52 s\n"),
		{"huds": r.map(func(x: Dictionary) -> String: return x.sub)})
	check("read-only-file-the-next-room-still-warns", r[1].warning_at_start.contains("Cannot save")
		and r[2].warning_at_start.contains("Cannot save"),
		{"warnings_at_start": r.map(func(x: Dictionary) -> String: return x.warning_at_start)})

	# The folder is a file.
	Fight.put(dir + "/blocker", "not a folder")
	var q := dir + "/blocker/best_time.json"
	BestTime.path = q
	var s: Array = await three_fights(f)
	var top: Array = Array(DirAccess.get_files_at(dir))
	check("folder-is-a-file-nothing-created", Fight.text_of(dir + "/blocker") == "not a folder" and top == ["blocker"],
		{"files": top})
	check("folder-is-a-file-warns-playable-best-in-memory", s[0].warning_at_start == ""
		and s[0].warning_at_end.contains("Cannot save")
		and s[0].sub.begins_with("Time 12.92 s   Best 12.92 s   NEW BEST (not saved)")
		and s[1].sub.begins_with("Time 10.52 s   Best 10.52 s   NEW BEST (not saved)")
		and s[2].sub.begins_with("Time 12.92 s   Best 10.52 s\n")
		and s.all(func(x: Dictionary) -> bool: return x.message == "THE GREAT WOLF FALLS"),
		{"huds": s.map(func(x: Dictionary) -> String: return x.sub), "warning": s[0].warning_at_end})
	finish()
