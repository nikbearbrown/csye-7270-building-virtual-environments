extends SceneTree
## A10 persistence (CHANGE-BRIEF section 3, "Corrupt"): for each kind of corrupt file, the room warns on the HUD at start,
## shows no best time and stays playable; reading never changes the file; the first new best keeps the corrupt file,
## renamed best_time.corrupt.json with its bytes unchanged, and writes a valid best_time.json.
## Kinds: not JSON, empty, an array, version missing, version a string, version 1.5, version 0, best_ticks missing,
## best_ticks a string, best_ticks 0, best_ticks negative, best_ticks 2.5. One more case: a best_time.corrupt.json from
## before is not overwritten (the new one is best_time.corrupt.2.json).
## Each kind has its own scratch folder user://a10-save-tests/corrupt/<kind>/ (the backstop's), and one real "fast" fight
## (tests/save_fight.gd). Reads only the HUD's visible text, the wolf's ai_state (through the helper) and the files at the
## test's path. Sets only BestTime.path. Never calls the save code.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_save_corrupt.gd 60
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.
## Run 4 (CHANGE-BRIEF revision 4, approved): the boss room's fireball interval is doubled, so the fights cast every
## 48 ticks (tests/save_fight.gd, tests/front_door.gd) and the expected times are rewritten: "slow" 282 -> 498 ticks
## (4.70 -> 8.30 s), "fast" 235 -> 451 (3.92 -> 7.52 s). Nothing else in this test changed.
## Run 5 (CHANGE-BRIEF revision 5, approved rewrite): the rock stops fireballs, so both fights are now the "peek"
## recipe (tests/save_fight.gd) and the expected times are rewritten: "slow" 498 -> 775 ticks (8.30 -> 12.92 s),
## "fast" 451 -> 631 (7.52 -> 10.52 s). Nothing else in this test changed.

const Fight := preload("res://tests/save_fight.gd")
const KINDS := {
	"not-json": '{"version": 1, "best_ticks": ',
	"empty": "",
	"array": "[1, 242]",
	"version-missing": '{"best_ticks": 242}',
	"version-string": '{"version": "1", "best_ticks": 242}',
	"version-fraction": '{"version": 1.5, "best_ticks": 242}',
	"version-zero": '{"version": 0, "best_ticks": 242}',
	"best-missing": '{"version": 1}',
	"best-string": '{"version": 1, "best_ticks": "242"}',
	"best-zero": '{"version": 1, "best_ticks": 0}',
	"best-negative": '{"version": 1, "best_ticks": -5}',
	"best-fraction": '{"version": 1, "best_ticks": 2.5}',
}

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
	Fight.scratch("corrupt")
	var f := Fight.new(self)
	for kind: String in KINDS:
		var dir := "user://a10-save-tests/corrupt/" + kind
		DirAccess.make_dir_recursive_absolute(dir)
		var p := dir + "/best_time.json"
		var bad: String = KINDS[kind]
		Fight.put(p, bad)
		BestTime.path = p
		var a: Dictionary = await f.fight("fast")
		var kept := dir + "/best_time.corrupt.json"
		var files: Array = Array(DirAccess.get_files_at(dir))
		files.sort()
		check("corrupt-%s-warned-playable-kept-and-replaced" % kind,
			a.warning_at_start.contains("damaged") and a.dead_tick > 0 and a.message == "THE GREAT WOLF FALLS"
			and a.sub.begins_with("Time 10.52 s   Best 10.52 s   NEW BEST") and Fight.text_of(kept) == bad
			and Fight.parsed(p) == {"version": 1, "best_ticks": a.dead_tick}
			and files == ["best_time.corrupt.json", "best_time.json"],
			{"warning_at_start": a.warning_at_start, "hud": a.sub, "kept": Fight.text_of(kept),
				"file": Fight.text_of(p), "files": files})

	# Reading alone never changes the file: a room starts and the fight is lost to nobody (no fight at all).
	var rd := "user://a10-save-tests/corrupt/read-only-look"
	DirAccess.make_dir_recursive_absolute(rd)
	var rp := rd + "/best_time.json"
	Fight.put(rp, "not json")
	BestTime.path = rp
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	root.add_child(room)
	for i in 10:
		await physics_frame
	var warn: String = room.get_node("UI/HUD").call("save_warning_text")
	room.queue_free()
	await process_frame
	var rfiles: Array = Array(DirAccess.get_files_at(rd))
	check("reading-a-corrupt-file-changes-nothing", warn.contains("damaged") and Fight.text_of(rp) == "not json"
		and rfiles == ["best_time.json"], {"warning": warn, "files": rfiles})

	# A corrupt file kept from before is not overwritten.
	var twice := "user://a10-save-tests/corrupt/twice"
	DirAccess.make_dir_recursive_absolute(twice)
	Fight.put(twice + "/best_time.corrupt.json", "older damage")
	Fight.put(twice + "/best_time.json", "newer damage")
	BestTime.path = twice + "/best_time.json"
	var b: Dictionary = await f.fight("fast")
	check("an-older-corrupt-copy-is-not-overwritten", Fight.text_of(twice + "/best_time.corrupt.json") == "older damage"
		and Fight.text_of(twice + "/best_time.corrupt.2.json") == "newer damage"
		and Fight.parsed(twice + "/best_time.json") == {"version": 1, "best_ticks": b.dead_tick},
		{"files": Array(DirAccess.get_files_at(twice))})
	finish()
