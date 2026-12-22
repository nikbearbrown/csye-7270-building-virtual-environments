extends SceneTree
## A10 persistence (CHANGE-BRIEF section 3, "Newer version"): a save file with version > 1 is warned about, shows no best
## time, keeps the game playable and is never overwritten, whatever else happens this session.
## Files: version 2 with a best of 10 ticks (faster than any fight, so a fight never beats it either way); version 3 with
## a best_ticks the reader must not even look at; version 2 with no best_ticks. Each in its own scratch folder
## user://a10-save-tests/newer/<kind>/ (the backstop's), with two real "fast" fights each (tests/save_fight.gd) in this
## session, then one "slow" fight; the test changes nothing in between.
## Reads only the HUD's visible text, the wolf's ai_state (through the helper) and the files at the test's path. Sets only
## BestTime.path. Never calls the save code.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_save_newer.gd 60
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.
## Run 5 (CHANGE-BRIEF revision 5, approved rewrite): the rock stops fireballs, so both fights are now the "peek"
## recipe (tests/save_fight.gd: "slow" 498 -> 775 ticks, "fast" 451 -> 631). This test asserts no time, so nothing in
## it changed.

const Fight := preload("res://tests/save_fight.gd")
const KINDS := {
	"v2": '{"version": 2, "best_ticks": 10}',
	"v3-other-fields": '{"version": 3, "best_ticks": "a later format", "laps": [1, 2]}',
	"v2-no-best": '{"version": 2}',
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
	Fight.scratch("newer")
	var f := Fight.new(self)
	for kind: String in KINDS:
		var dir := "user://a10-save-tests/newer/" + kind
		DirAccess.make_dir_recursive_absolute(dir)
		var p := dir + "/best_time.json"
		var text: String = KINDS[kind]
		Fight.put(p, text)
		var sha := FileAccess.get_sha256(p)
		BestTime.path = p
		var fights: Array = []
		for recipe in ["fast", "fast", "slow"]:
			fights.append(await f.fight(recipe))
		var huds: Array = fights.map(func(x: Dictionary) -> String: return x.sub)
		var warned: bool = fights.all(func(x: Dictionary) -> bool: return x.warning_at_start.contains("newer"))
		var no_best: bool = fights.all(func(x: Dictionary) -> bool:
			return (x.dead_tick > 0 and x.message == "THE GREAT WOLF FALLS" and not x.sub.contains("Best")
				and not x.sub.contains("NEW BEST")))
		var files: Array = Array(DirAccess.get_files_at(dir))
		check("newer-%s-warned-on-every-start" % kind, warned,
			{"warnings": fights.map(func(x: Dictionary) -> String: return x.warning_at_start)})
		check("newer-%s-no-best-shown-and-playable" % kind, no_best, {"huds": huds})
		check("newer-%s-never-overwritten-after-three-fights" % kind, FileAccess.get_sha256(p) == sha
			and files == ["best_time.json"], {"file": Fight.text_of(p), "files": files})
	finish()
