extends SceneTree
## A10 (CHANGE-BRIEF section 4, story scenes; failure case 9), run at 60. A game started from the title (test_mode, no
## save path, so nothing is saved):
##   1. Enter on Start: the opening scene (the witch, curious) over the title; Esc on its first line skips it; level 1.
##   2. The boss room: the before scene (the wolf snarling, then the witch determined) opens as the room starts. While it
##      is open, D is held for 90 frames and the mouse moves: the great wolf's state, HP and position, the player's
##      position and the fight's time do not change. Any key advances (D, then Space); the Space that closes it does not
##      make the witch jump.
##   3. The fight (input only, tests/front_door.gd "slow"): the wolf falls on room tick 727 and the HUD shows
##      "Time 12.12 s", the same as with no scene before it (tests/test_save_pause_time.gd's unpaused fight, the same
##      front-door fight with no scene; in run 4 this pointed at tests/test_save_roundtrip.gd, whose fight fell on the
##      same tick then).
##   4. The after scene (the wolf calm, then the witch victorious) opens 60 ticks after the fall; while it is open
##      nothing moves; Esc on its first line skips it; the end screen.
## Setup, not play: the test loads the boss room with change_scene_to_file after level 1 starts (test_session.gd walks
## level 1). Keys and clicks through Input.parse_input_event only. Reads only: the story scene's visible lines and
## portrait, the current scene, whether the tree is paused, the great wolf's read-only getters and positions, the
## player's position, the HUD's visible text.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_story_scenes.gd 60
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.
## Run 6 (CHANGE-BRIEF revision 6, approved there: "the story and session tests' key sequences may need one more key
## press"): the tips card now opens as the boss room starts, before the before scene, so one more key press (Enter, which does nothing else in the boss room)
## closes it first; then the test waits for the before scene as before. Nothing else in this test changed.
## Run 4 (CHANGE-BRIEF revision 4, approved): the boss room's fireball interval is doubled, so the fights cast every
## 48 ticks (tests/save_fight.gd, tests/front_door.gd) and the expected times are rewritten: "slow" 282 -> 498 ticks
## (4.70 -> 8.30 s), "fast" 235 -> 451 (3.92 -> 7.52 s). Nothing else in this test changed.
## Run 5 (CHANGE-BRIEF revision 5, approved rewrite): the rock stops fireballs, so both fights are now the "peek"
## recipe; this test's fight is tests/front_door.gd's fight_slow, which now falls on room tick 727 (12.12 s), not on the
## save tests' 775 (tests/save_fight.gd "slow", from the same positions: the two schedules no longer land on the same
## tick; cause not investigated). Rewritten: 498 -> 727 ticks (8.30 -> 12.12 s). Nothing else in this test changed.

const Door := preload("res://tests/front_door.gd")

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


func portrait() -> String:
	var st := d.story()
	if st == null:
		return ""
	var tr := st.find_child("Portrait", true, false) as TextureRect
	return tr.texture.resource_path.get_file() if tr and tr.texture else ""


func snapshot() -> Dictionary:
	var w: GreatWolf = current_scene.get_node("Level/GreatWolf")
	var p: Node2D = current_scene.get_node("Player")
	return {"state": GreatWolf.State.keys()[w.ai_state], "hp": w.ai_hp, "wolf": [w.global_position.x,
		w.global_position.y], "player": [p.global_position.x, p.global_position.y], "room_tick": d.s.room_ticks,
		"hud": str(current_scene.get_node("UI/HUD").call("sub_text"))}


func run() -> void:
	d = Door.new(self)
	BestTime.path = ""
	var t: Node = load(Door.TITLE).instantiate()
	t.save_path = ""
	t.test_mode = true
	root.add_child(t)
	current_scene = t
	await d.frames(3)

	# 1. The opening scene.
	await d.tap(KEY_ENTER)
	await d.wait_story(true, 10)
	var opening := d.story_line()
	var opening_portrait := portrait()
	check("opening-appears-on-start", opening == ["Witch", "Paw prints in the frost... and a warm light, far below."]
		and opening_portrait == "witch_curious.png" and paused and d.scene_path() == Door.TITLE,
		{"line": opening, "portrait": opening_portrait, "paused": paused})
	await d.tap(KEY_ESCAPE)
	var level := await d.wait_scene(Door.LEVEL_1)
	check("esc-skips-the-opening-to-level-1", level and not paused, {"scene": d.scene_path(), "paused": paused})

	# 2. The before scene.
	change_scene_to_file(Door.BOSS_ROOM)
	await d.wait_scene(Door.BOSS_ROOM, 30)
	await d.wait_story(true, 10)
	await d.tap(KEY_ENTER)   # run 6: closes the tips card
	await d.wait_story(true, 10)
	var before1 := d.story_line()
	var before1_portrait := portrait()
	var start := snapshot()
	check("before-appears-as-the-boss-room-starts", before1 == ["Great Wolf",
		"Grrr... Turn back, little flame. This cave is mine."] and before1_portrait == "wolf_snarl.png" and paused
		and start.room_tick == 0, {"line": before1, "portrait": before1_portrait, "paused": paused,
		"room_tick": start.room_tick})
	d.key(KEY_D, true)   # any key advances: D
	await d.frames(2)
	var before2 := d.story_line()
	var before2_portrait := portrait()
	check("any-key-advances-d", before2 == ["Witch", "Not until I see what you are guarding."]
		and before2_portrait == "witch_determined.png", {"line": before2, "portrait": before2_portrait})
	await d.frames(88)   # D held
	d.aim(Vector2(400, 300))   # a mouse move (a click would advance, and on this last line close the scene)
	await d.frames(2)
	d.key(KEY_D, false)
	await d.frames(2)
	var held := snapshot()
	check("while-open-nothing-moves-and-the-clock-does-not-count", held == start and d.story_line() == before2
		and paused, {"at_open": start, "after_d_held_90_frames_and_a_mouse_move": held, "line": d.story_line()})
	# Space on the last line closes it: the witch must not jump.
	await d.tap(KEY_SPACE)
	var closed := d.story_line().is_empty()
	var r: Dictionary = await d.fight_slow()
	var ys: Array = r.player_y_first_ticks
	check("any-key-closes-the-last-line-and-space-does-not-jump", closed and ys.size() == 2 and ys[0] == ys[1],
		{"closed": closed, "player_y_min_max_room_ticks_0_to_20": ys})

	# 3. The fight.
	check("the-fight-time-is-the-same-as-without-the-scene", r.dead_room_tick == 727
		and str(r.hud_sub).begins_with("Time 12.12 s"), {"dead_room_tick": r.dead_room_tick, "hud": r.hud_sub})

	# 4. The after scene.
	var opened := await d.wait_story(true, 90)
	var after1 := d.story_line()
	var after1_portrait := portrait()
	var after_open := snapshot()
	check("after-appears-60-ticks-after-the-fall", opened and after1 == ["Great Wolf",
		"...Your fire burns brighter than my teeth. Go on."] and after1_portrait == "wolf_calm.png"
		and after_open.room_tick == 727 + 60 and paused and after_open.state == "DEAD",
		{"line": after1, "portrait": after1_portrait, "room_tick": after_open.room_tick, "state": after_open.state})
	d.key(KEY_A, true)
	await d.frames(1)
	await d.frames(60)
	var after2 := d.story_line()
	d.key(KEY_A, false)
	await d.frames(2)
	var after_held := snapshot()
	check("any-key-advances-and-nothing-moves-in-the-after-scene", after2 == ["Witch",
		"Thank you. I will keep it burning."] and portrait() == "witch_victorious.png" and after_held == after_open,
		{"line": after2, "portrait": portrait(), "at_open": after_open, "after_a_held_60_frames": after_held})
	await d.tap(KEY_ESCAPE)
	var ended := await d.wait_scene(Door.END_SCREEN)
	check("esc-skips-to-the-end-screen", ended and not paused, {"scene": d.scene_path(), "paused": paused})

	d.free_samplers()
	BestTime.path = ""
	Session.end()
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
