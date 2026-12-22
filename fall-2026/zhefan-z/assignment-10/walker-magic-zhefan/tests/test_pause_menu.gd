extends SceneTree
## A10 (CHANGE-BRIEF section 4, the pause menu; failure case 3), run at 60. Esc during play opens the pause menu (Resume,
## Restart, Title, Quit) with focus on Resume; arrows and W/S move focus; Space activates nothing; Enter on Resume and
## Esc again both resume; Restart reloads the current room; Title goes to the title screen with focus on Start. While
## the menu is open the great wolf's tree is frozen (its state, HP and position, and the player's position, do not
## change) and the fight's time does not count.
## The boss room (res://game/boss_room.tscn, default positions: player 60, wolf 500, seed 9) and level 1
## (res://game/main.tscn), each loaded as the current scene with change_scene_to_file, so Restart's reload_current_scene
## has a scene to reload. No save path is set, so nothing is saved.
## Keys through Input.parse_input_event only. Reads only: the focus owner, whether the pause menu is visible, the HUD's
## visible text, the current scene (and whether it is a new instance), the great wolf's read-only getters (ai_state,
## ai_hp) and positions. Quit is not tested here: in play it ends the game (a play check).
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_pause_menu.gd 60
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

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


func menu_open() -> bool:
	var m := current_scene.get_node_or_null("UI/PauseMenu") as Control
	return m != null and m.visible


func hud_text() -> String:
	return str(current_scene.get_node("UI/HUD").call("message_text"))


func snapshot() -> Dictionary:
	var w: GreatWolf = current_scene.get_node("Level/GreatWolf")
	var p: Node2D = current_scene.get_node("Player")
	return {"state": GreatWolf.State.keys()[w.ai_state], "hp": w.ai_hp, "wolf_x": w.global_position.x,
		"player_x": p.global_position.x, "room_tick": d.s.room_ticks}


func run() -> void:
	d = Door.new(self)
	BestTime.path = ""

	# The boss room.
	change_scene_to_file(Door.BOSS_ROOM)
	await d.wait_scene(Door.BOSS_ROOM)
	await d.frames(40)
	var room := current_scene
	check("closed-and-no-focus-during-play", not menu_open() and d.focus_name() == "" and not paused,
		{"menu": menu_open(), "focus": d.focus_name()})
	await d.tap(KEY_ESCAPE)
	check("esc-opens-the-menu-with-focus-on-resume", menu_open() and paused and d.focus_name() == "Resume"
		and hud_text() == "PAUSED", {"menu": menu_open(), "paused": paused, "focus": d.focus_name(), "hud": hud_text()})
	var frozen_at := snapshot()
	var moves := []
	for k: Key in [KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_UP, KEY_UP, KEY_UP, KEY_UP, KEY_S, KEY_W]:
		await d.tap(k)
		moves.append(d.focus_name())
	check("arrows-and-w-s-move-focus-and-stop-at-the-ends", moves ==
		["Restart", "Title", "Quit", "Quit", "Title", "Restart", "Resume", "Resume", "Restart", "Resume"],
		{"moves": moves})
	await d.tap(KEY_SPACE)
	await d.frames(30)
	var still := snapshot()
	check("space-activates-nothing", menu_open() and paused and d.focus_name() == "Resume",
		{"menu": menu_open(), "paused": paused, "focus": d.focus_name()})
	check("tree-frozen-while-the-menu-is-open", still == frozen_at, {"opened": frozen_at, "after_60_frames": still})
	await d.tap(KEY_ENTER)
	await d.frames(10)
	var after_resume := snapshot()
	check("enter-on-resume-resumes", not menu_open() and not paused and d.focus_name() == "" and hud_text() == ""
		and after_resume.room_tick > still.room_tick, {"menu": menu_open(), "paused": paused,
		"focus": d.focus_name(), "hud": hud_text(), "room_tick": after_resume.room_tick})
	await d.tap(KEY_ESCAPE)
	var reopened := menu_open() and d.focus_name() == "Resume"
	await d.tap(KEY_ESCAPE)
	await d.frames(2)
	check("esc-again-resumes", reopened and not menu_open() and not paused and hud_text() == "",
		{"reopened_with_focus_on_resume": reopened, "menu": menu_open(), "paused": paused})

	# Restart reloads the room: a new instance at its start positions, unpaused, no menu.
	await d.frames(30)
	var before_restart := snapshot()
	await d.tap(KEY_ESCAPE)
	await d.tap(KEY_DOWN)
	await d.tap(KEY_ENTER)
	await d.frames(4)
	var restarted := current_scene != room and d.scene_path() == Door.BOSS_ROOM
	var fresh := snapshot() if restarted else {}
	check("restart-reloads-the-boss-room", restarted and not paused and not menu_open() and fresh.hp == GreatWolf.MAX_HP
		and fresh.player_x == 60.0 and absf(fresh.wolf_x - 500.0) < 5.0 and fresh.room_tick <= 6,
		{"new_instance": restarted, "paused": paused, "before": before_restart, "after": fresh})

	# Title.
	await d.frames(20)
	await d.tap(KEY_ESCAPE)
	await d.tap(KEY_S)
	await d.tap(KEY_S)
	var on_title := d.focus_name()
	await d.tap(KEY_ENTER)
	var titled := await d.wait_scene(Door.TITLE)
	await d.frames(1)
	check("title-goes-to-the-title-screen-with-focus-on-start", on_title == "Title" and titled and not paused
		and d.focus_name() == "Start", {"focus_before": on_title, "scene": d.scene_path(), "paused": paused,
		"focus": d.focus_name()})

	# Level 1: the same menu.
	change_scene_to_file(Door.LEVEL_1)
	await d.wait_scene(Door.LEVEL_1)
	await d.frames(20)
	var level := current_scene
	var p: Node2D = level.get_node("Player")
	d.key(KEY_D, true)   # walking right when Esc is pressed, and D held all through the pause
	await d.frames(20)
	var walking_x := p.global_position.x
	await d.tap(KEY_ESCAPE)
	var lv_open := menu_open() and paused and d.focus_name() == "Resume"
	var px := p.global_position.x
	await d.frames(30)
	var px_after := p.global_position.x
	d.key(KEY_D, false)
	check("level-1-esc-opens-the-menu-and-the-walk-stops", walking_x > 60.0 and lv_open and px_after == px,
		{"menu": menu_open(), "focus": d.focus_name(), "x_walking": walking_x, "x_paused": [px, px_after]})
	await d.tap(KEY_DOWN)
	await d.tap(KEY_ENTER)
	await d.frames(4)
	check("level-1-restart-reloads-level-1", current_scene != level and d.scene_path() == Door.LEVEL_1
		and not paused and not menu_open(), {"scene": d.scene_path(), "paused": paused})

	d.free_samplers()
	BestTime.path = ""
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
