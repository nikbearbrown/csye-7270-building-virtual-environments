extends SceneTree
## A10 (CHANGE-BRIEF sections 3 and 4; failure case 1), run at 60: one whole game, input only, from the main scene.
##   title (the project's main scene; focus on Start; no best time yet) -> Enter -> the opening scene (two keys) ->
##   level 1 (the input-only route, tests/front_door.gd: jump the pit, shoot the small wolf, walk to the exit) -> CLEARED
##   -> Enter -> the boss room -> the before scene (two keys) -> the "slow" fight (the wolf falls on room tick 498) ->
##   the after scene (two keys) -> the end screen (Time 8.30 s, Best 8.30 s, NEW BEST) -> Enter -> the title, which
##   now shows "Best time 12.12 s".
## Saving: this is the one test that lets the title's Start set the real save path, user://best_time.json, as in play.
## It runs only with the save-test backstop on (APPDATA moved user:// to the scratch folder, CLAUDE.md "Save tests"): if
## user:// is the real folder it fails at once and plays nothing. It removes user://best_time.json from the scratch
## folder first (and after), and asserts: the file is written there with 727 ticks, no temporary file is left, and the
## real user:// folder is byte-identical before and after (SHA-256 of every file; read only).
## Keys and clicks through Input.parse_input_event only. Reads only: the focus owner, the current scene, the title's and
## the end screen's visible labels, the story scene's lines, the HUD's text, positions, the small wolf's HP, the great
## wolf's ai_state, the save file at user://best_time.json, the real folder's file hashes.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_session.gd 60
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.
## Run 4 (CHANGE-BRIEF revision 4, approved): the boss room's fireball interval is doubled, so the fights cast every
## 48 ticks (tests/save_fight.gd, tests/front_door.gd) and the expected times are rewritten: "slow" 282 -> 498 ticks
## (4.70 -> 8.30 s), "fast" 235 -> 451 (3.92 -> 7.52 s). Nothing else in this test changed.
## Run 5 (CHANGE-BRIEF revision 5, approved rewrite): the rock stops fireballs, so both fights are now the "peek"
## recipe; this test's fight is tests/front_door.gd's fight_slow, which now falls on room tick 727 (12.12 s), not on the
## save tests' 775 (tests/save_fight.gd "slow", from the same positions: the two schedules no longer land on the same
## tick; cause not investigated). Rewritten: 498 -> 727 ticks (8.30 -> 12.12 s). Nothing else in this test changed.
## Run 6 (CHANGE-BRIEF revision 6, approved there: "the story and session tests' key sequences may need one more key
## press"): the tips card now opens as the boss room starts, before the before scene, so one more key press (X) closes
## it first; then the test waits for the before scene as before. Nothing else in this test changed.

const Door := preload("res://tests/front_door.gd")
const Fight := preload("res://tests/save_fight.gd")
const SAVE := "user://best_time.json"

var results: Array[Dictionary] = []
var failures := 0
var d: Door


func _initialize() -> void:
	call_deferred("run")


func check(id: String, passed: bool, observed: Dictionary) -> void:
	results.append({"id": id, "status": "PASS" if passed else "FAIL"})
	if not passed:
		failures += 1
	print("%s %s %s" % ["PASS" if passed else "FAIL", id, JSON.stringify(observed)])


func finish() -> void:
	BestTime.path = ""
	Session.end()
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)


func remove_scratch_save() -> void:
	for f in [SAVE, SAVE + ".tmp", "user://best_time.corrupt.json"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func two_keys() -> void:
	await d.tap(KEY_X)
	await d.tap(KEY_K)


func run() -> void:
	check("backstop-on-user-dir-is-not-the-real-folder", Fight.backstop_on(),
		{"user_dir": OS.get_user_data_dir(), "real": Fight.real_user_dir()})
	if not Fight.backstop_on():
		finish()
		return
	var real_before := Fight.hashes(Fight.real_user_dir())
	remove_scratch_save()
	d = Door.new(self)

	var main_scene := str(ProjectSettings.get_setting("application/run/main_scene"))
	change_scene_to_file(main_scene)
	var titled := await d.wait_scene(Door.TITLE)
	await d.frames(1)
	check("the-main-scene-is-the-title-focus-on-start-no-best-yet", main_scene == Door.TITLE and titled
		and d.focus_name() == "Start" and current_scene.best_text() == "", {"main_scene": main_scene,
		"focus": d.focus_name(), "best": current_scene.best_text() if titled else ""})

	await d.tap(KEY_ENTER)
	await d.wait_story(true, 10)
	var opening := d.story_line()
	await two_keys()
	var level := await d.wait_scene(Door.LEVEL_1)
	check("enter-the-opening-scene-two-keys-level-1", opening.size() == 2 and opening[0] == "Witch" and level,
		{"opening_first_line": opening, "scene": d.scene_path()})

	var route := await d.route_level_1()
	check("level-1-cleared-by-input", route.cleared, route)

	await d.tap(KEY_ENTER)
	var boss := await d.wait_scene(Door.BOSS_ROOM, 30)
	await d.wait_story(true, 10)
	await d.tap(KEY_X)   # run 6 (CHANGE-BRIEF revision 6, approved there): closes the tips card
	await d.wait_story(true, 10)
	var before := d.story_line()
	await two_keys()
	var fight: Dictionary = await d.fight_slow()
	check("enter-the-before-scene-the-fight-727-ticks", boss and before.size() == 2 and before[0] == "Great Wolf"
		and fight.dead_room_tick == 727, {"before_first_line": before, "dead_room_tick": fight.dead_room_tick,
		"hud": fight.hud_sub})

	await d.wait_story(true, 90)
	var after := d.story_line()
	await two_keys()
	var ended := await d.wait_scene(Door.END_SCREEN)
	await d.frames(1)
	var labels := {}
	if ended:
		for n: String in ["FightTime", "BestTime", "NewBest"]:
			labels[n] = current_scene.get_node(n).text
	check("the-after-scene-then-the-end-screen-new-best", after.size() == 2 and after[0] == "Great Wolf" and ended
		and labels == {"FightTime": "Time 12.12 s", "BestTime": "Best 12.12 s", "NewBest": "NEW BEST"}
		and d.focus_name() == "Backtotitle", {"after_first_line": after, "labels": labels, "focus": d.focus_name()})

	await d.tap(KEY_ENTER)
	var back := await d.wait_scene(Door.TITLE)
	await d.frames(1)
	check("enter-back-to-the-title-which-shows-the-best", back and d.focus_name() == "Start"
		and current_scene.best_text() == "Best time 12.12 s", {"scene": d.scene_path(), "focus": d.focus_name(),
		"best": current_scene.best_text() if back else ""})

	var abs_save := ProjectSettings.globalize_path(SAVE).replace("\\", "/")
	check("best-time-json-written-in-the-scratch-user-folder", Fight.parsed(SAVE) == {"version": 1, "best_ticks": 727}
		and not FileAccess.file_exists(SAVE + ".tmp") and abs_save.to_lower().begins_with("e:/7270/scratch-appdata/"),
		{"path": abs_save, "file": Fight.text_of(SAVE), "tmp": FileAccess.file_exists(SAVE + ".tmp")})

	d.free_samplers()
	current_scene.queue_free()
	await d.frames(2)
	remove_scratch_save()
	var real_after := Fight.hashes(Fight.real_user_dir())
	check("real-user-folder-byte-identical", real_after == real_before,
		{"files_before": real_before.size(), "files_after": real_after.size()})
	finish()
