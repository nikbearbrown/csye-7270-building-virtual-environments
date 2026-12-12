extends SceneTree
## A10 (CHANGE-BRIEF revision 2 "paused ticks are not counted", read from the scene file in run 2, tested here now the
## pause menu exists), run at 60. The same input-only boss fight (tests/front_door.gd "slow": default positions, a cast
## every 48 room ticks from room tick 4) three times, each in a fresh scratch folder:
##   1. no pause:                                              the wolf falls on room tick 727; 727 saved; 12.12 s;
##   2. Esc on room tick 110 (between casts), Esc again 45 ticks later (the pause menu open all that time);
##   3. Esc on room tick 210 (between casts: 196 aims, 198 presses, 200 releases, 244 aims), Esc again 90 ticks later.
## Each paused fight must record the same time as the unpaused one (727 ticks in the file, "Time 12.12 s" on the HUD),
## while the wall-clock physics ticks of the fight are longer by the pause.
## Sets only BestTime.path (a scratch file; the property the save code reads) before loading the boss room with
## change_scene_to_file. Keys and clicks through Input.parse_input_event only. Reads only: the great wolf's ai_state and
## position, the HUD's visible text, the save file at the test's path.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_save_pause_time.gd 60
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
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)


## One fight in a fresh boss room with the save path in a fresh scratch folder.
func one(name: String, pause_at: int, pause_for: int) -> Dictionary:
	var p := Fight.scratch("pause-time-" + name) + "/best_time.json"
	BestTime.path = p
	change_scene_to_file(Door.BOSS_ROOM)
	# Start the fight helper in the frame the room becomes current (before its first casts).
	for i in 30:
		if d.scene_path() == Door.BOSS_ROOM and current_scene.is_node_ready():
			break
		await d.frames(1)
	var all_start := d.a.all_ticks
	var r: Dictionary = await d.fight_slow(pause_at, pause_for)
	r["all_ticks"] = d.a.all_ticks - all_start
	r["file"] = Fight.parsed(p)
	r["hud_sub"] = str(r.hud_sub).get_slice("\n", 0)
	return r


func run() -> void:
	check("backstop-on-user-dir-is-not-the-real-folder", Fight.backstop_on(),
		{"user_dir": OS.get_user_data_dir(), "real": Fight.real_user_dir()})
	if not Fight.backstop_on():
		finish()
		return
	d = Door.new(self)
	var a := await one("none", -1, 0)
	check("unpaused-fight-727-ticks-12-12-s", a.dead_room_tick == 727 and a.file == {"version": 1, "best_ticks": 727}
		and a.hud_sub == "Time 12.12 s   Best 12.12 s   NEW BEST", a)
	var b := await one("45", 110, 45)
	check("paused-45-ticks-records-the-same-time", b.paused_all_ticks == 45 and b.dead_room_tick == 727
		and b.file == {"version": 1, "best_ticks": 727} and b.hud_sub == a.hud_sub, b)
	check("the-45-tick-pause-took-wall-clock-ticks", b.all_ticks >= a.all_ticks + 45,
		{"unpaused_all_ticks": a.all_ticks, "paused_all_ticks": b.all_ticks})
	var c := await one("90", 210, 90)
	check("paused-90-ticks-late-records-the-same-time", c.paused_all_ticks == 90 and c.dead_room_tick == 727
		and c.file == {"version": 1, "best_ticks": 727} and c.hud_sub == a.hud_sub, c)
	d.free_samplers()
	if current_scene:
		current_scene.queue_free()
	await d.frames(2)
	finish()
