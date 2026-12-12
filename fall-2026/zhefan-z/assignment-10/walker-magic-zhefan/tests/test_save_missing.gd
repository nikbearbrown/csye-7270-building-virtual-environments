extends SceneTree
## A10 persistence (CHANGE-BRIEF section 3, "Missing file"): no best time yet, no warning, playable; the first fight
## creates the file. The save path is set by the test to user://a10-save-tests/missing/best_time.json (the backstop's
## scratch folder); the file does not exist.
## Real boss fights through the game loop (tests/save_fight.gd). Reads only the HUD's visible text, the wolf's ai_state
## (through the helper) and the save file at the test's path. Sets only BestTime.path. Never calls the save code.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_save_missing.gd 60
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
	var dir := Fight.scratch("missing")
	var p := dir + "/best_time.json"
	BestTime.path = p
	var f := Fight.new(self)
	var a: Dictionary = await f.fight("fast")
	check("no-warning-on-the-hud-at-start", a.warning_at_start == "", {"warning": a.warning_at_start})
	check("playable-the-fight-ends-with-the-end-screen", a.dead_tick > 0 and a.message == "THE GREAT WOLF FALLS",
		{"dead_tick": a.dead_tick, "message": a.message})
	check("no-best-before-so-this-one-is-new", a.sub.begins_with("Time 10.52 s   Best 10.52 s   NEW BEST")
		and a.warning_at_end == "", {"hud": a.sub, "warning": a.warning_at_end})
	check("the-file-is-created-with-the-fights-ticks", Fight.parsed(p) == {"version": 1, "best_ticks": a.dead_tick}
		and not FileAccess.file_exists(p + ".tmp"), {"file": Fight.text_of(p)})
	finish()
