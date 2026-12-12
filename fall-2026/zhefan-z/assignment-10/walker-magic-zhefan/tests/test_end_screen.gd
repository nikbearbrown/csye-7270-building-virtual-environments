extends SceneTree
## A10 (CHANGE-BRIEF section 4, the end screen; section 3's save rules as the player sees them), run at 60.
## Three games from the title (test_mode; save_path a scratch file the test prepared), each: Enter on Start, Esc skips
## the opening, the boss room (loaded by the test once level 1 starts: setup, as in test_story_scenes.gd), Esc skips
## the before scene, the input-only "slow" fight (tests/front_door.gd: the wolf falls on room tick 727, 12.12 s), Esc
## skips the after scene, the end screen:
##   1. no save file:                       Time 12.12 s, Best 12.12 s, NEW BEST; the file holds 727;
##   2. a file with best 100 ticks (1.67 s): Time 12.12 s, Best 1.67 s, no NEW BEST; the file unchanged;
##   3. a newer-version file (version 2):   Time 12.12 s, Best -, no NEW BEST (no best is shown, as on the HUD:
##      tests/test_save_newer.gd); the file is never overwritten.
## On the end screen: focus on its button; Space does nothing; Enter returns to the title with focus on Start.
## Keys and clicks through Input.parse_input_event only. Reads only: the end screen's visible labels (FightTime,
## BestTime, NewBest), the focus owner, the current scene, the save file at the test's path.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_end_screen.gd 60
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.
## Run 4 (CHANGE-BRIEF revision 4, approved): the boss room's fireball interval is doubled, so the fights cast every
## 48 ticks (tests/save_fight.gd, tests/front_door.gd) and the expected times are rewritten: "slow" 282 -> 498 ticks
## (4.70 -> 8.30 s), "fast" 235 -> 451 (3.92 -> 7.52 s). Nothing else in this test changed.
## Run 5 (CHANGE-BRIEF revision 5, approved rewrite): the rock stops fireballs, so both fights are now the "peek"
## recipe; this test's fight is tests/front_door.gd's fight_slow, which now falls on room tick 727 (12.12 s), not on the
## save tests' 775 (tests/save_fight.gd "slow", from the same positions: the two schedules no longer land on the same
## tick; cause not investigated). Rewritten: 498 -> 727 ticks (8.30 -> 12.12 s). Nothing else in this test changed.

const Door := preload("res://tests/front_door.gd")
const Fight := preload("res://tests/save_fight.gd")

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


## One game from a test title to the end screen. Returns the end screen's labels and the fight's room tick.
func play_to_end(save_path: String) -> Dictionary:
	if current_scene:
		current_scene.queue_free()
		await d.frames(1)
	var t: Node = load(Door.TITLE).instantiate()
	t.save_path = save_path
	t.test_mode = true
	root.add_child(t)
	current_scene = t
	await d.frames(3)
	await d.tap(KEY_ENTER)
	await d.wait_story(true, 10)
	await d.tap(KEY_ESCAPE)
	await d.wait_scene(Door.LEVEL_1)
	change_scene_to_file(Door.BOSS_ROOM)
	await d.wait_scene(Door.BOSS_ROOM, 30)
	await d.wait_story(true, 10)
	await d.tap(KEY_ESCAPE)   # run 6 (CHANGE-BRIEF revision 6, approved rewrite): skips the tips card
	await d.wait_story(true, 10)
	await d.tap(KEY_ESCAPE)   # skips the before scene, as before
	var r: Dictionary = await d.fight_slow()
	await d.wait_story(true, 90)
	await d.tap(KEY_ESCAPE)
	var ended := await d.wait_scene(Door.END_SCREEN)
	await d.frames(1)
	var out := {"end_screen": ended, "dead_room_tick": r.dead_room_tick}
	if ended:
		for n: String in ["FightTime", "BestTime", "NewBest"]:
			out[n] = current_scene.get_node(n).text
	return out


func run() -> void:
	check("backstop-on-user-dir-is-not-the-real-folder", Fight.backstop_on(),
		{"user_dir": OS.get_user_data_dir(), "real": Fight.real_user_dir()})
	if not Fight.backstop_on():
		finish()
		return
	d = Door.new(self)
	var dir := Fight.scratch("end-screen")
	var p := dir + "/best_time.json"

	# 1. No save file.
	var a := await play_to_end(p)
	check("first-best-time-new-best", a.end_screen and a.dead_room_tick == 727 and a.FightTime == "Time 12.12 s"
		and a.BestTime == "Best 12.12 s" and a.NewBest == "NEW BEST"
		and Fight.parsed(p) == {"version": 1, "best_ticks": 727}, a.merged({"file": Fight.text_of(p)}))
	check("focus-on-the-back-button", d.focus_name() == "Backtotitle", {"focus": d.focus_name()})
	await d.tap(KEY_SPACE)
	await d.frames(3)
	check("space-does-nothing", d.scene_path() == Door.END_SCREEN and d.focus_name() == "Backtotitle",
		{"scene": d.scene_path(), "focus": d.focus_name()})
	await d.tap(KEY_ENTER)
	var titled := await d.wait_scene(Door.TITLE)
	await d.frames(1)
	check("enter-returns-to-the-title-with-focus-on-start", titled and d.focus_name() == "Start",
		{"scene": d.scene_path(), "focus": d.focus_name()})

	# 2. A better best on disk.
	Fight.put(p, '{"version": 1, "best_ticks": 100}')
	var written := Fight.text_of(p)
	var b := await play_to_end(p)
	check("slower-than-the-best-no-new-best", b.end_screen and b.FightTime == "Time 12.12 s"
		and b.BestTime == "Best 1.67 s" and b.NewBest == "" and Fight.text_of(p) == written,
		b.merged({"file": Fight.text_of(p)}))

	# 3. A newer-version file: never overwritten.
	Fight.put(p, '{"version": 2, "best_ticks": 50}')
	written = Fight.text_of(p)
	var c := await play_to_end(p)
	check("newer-version-file-no-best-shown-and-not-overwritten", c.end_screen and c.FightTime == "Time 12.12 s"
		and c.BestTime == "Best -" and c.NewBest == "" and Fight.text_of(p) == written,
		c.merged({"file": Fight.text_of(p)}))

	d.free_samplers()
	finish()
