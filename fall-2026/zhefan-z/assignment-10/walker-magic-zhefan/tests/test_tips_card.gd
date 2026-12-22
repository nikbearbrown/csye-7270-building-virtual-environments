extends SceneTree
## A10 (CHANGE-BRIEF revision 6, the tips card), run at 30, 60 and 144. Two games started from the title (test_mode, no save path,
## so nothing is saved). In each: Enter on Start, Esc skips the opening, level 1 starts, and the test loads the boss
## room (change_scene_to_file, as test_story_scenes.gd does: setup, not play).
##   1. The tips card opens as the boss room starts, before the before scene: its lines are the two tips of revision 6,
##      it shows no portrait, the tree is paused and the fight's clock is at 0.
##   2. Any key advances; the card has one page, so Shift (a key like any other here) closes it: one frame after the
##      press the card's lines are gone (hidden at 60 and 144 fps; at 30 fps a frame runs two ticks, so the before
##      scene may already show), and nothing has moved.
##   3. The before scene ("Great Wolf") opens as the card closes, before any room tick; the Shift never dashes.
##   4. Second game: while the card is open for 90 frames and the mouse moves, the great wolf's state, HP and position
##      and the player's position do not change; Esc skips the card, and the before scene still opens; once both are
##      closed the fight runs.
## Keys and clicks through Input.parse_input_event only. Reads only: the story scene's visible lines and portrait, the
## current scene, whether the tree is paused, the great wolf's read-only getters and position, the player's position.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_tips_card.gd 60      # also 30 and 144
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const Door := preload("res://tests/front_door.gd")
const TIPS := "Shift: dash. You cannot be hurt while dashing; dash through its lunge.\nHit it during the red warning to interrupt it. Gold means armoured: dodge instead."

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
		w.global_position.y], "player": [p.global_position.x, p.global_position.y], "room_tick": d.s.room_ticks}


## Title -> Start -> Esc skips the opening -> level 1 -> the boss room. Returns whether the boss room started.
func new_game_to_boss_room() -> bool:
	BestTime.path = ""
	var t: Node = load(Door.TITLE).instantiate()
	t.save_path = ""
	t.test_mode = true
	if current_scene:
		change_scene_to_node(t)
		await d.wait_scene(Door.TITLE, 30)
	else:
		root.add_child(t)
		current_scene = t
	await d.frames(3)
	await d.tap(KEY_ENTER)
	await d.wait_story(true, 10)
	await d.tap(KEY_ESCAPE)
	await d.wait_scene(Door.LEVEL_1)
	change_scene_to_file(Door.BOSS_ROOM)
	return await d.wait_scene(Door.BOSS_ROOM, 30)


func run() -> void:
	d = Door.new(self)
	Session.end()

	# 1. The card opens first.
	var room := await new_game_to_boss_room()
	await d.wait_story(true, 10)
	var card := d.story_line()
	var card_portrait := portrait()
	var start := snapshot()
	check("tips-card-opens-first-as-the-boss-room-starts", room and card == ["Tips", TIPS] and card_portrait == ""
		and paused and start.room_tick == 0, {"line": card, "portrait": card_portrait, "paused": paused,
		"room_tick": start.room_tick})

	# 2. Shift is "any key" here: it closes the one-page card (its box hides on the frame the press arrives), and moves
	# nothing. A mouse move first, which does nothing.
	d.aim(Vector2(400, 300))
	await d.frames(2)
	d.key(KEY_SHIFT, true)
	await d.frames(1)
	var after_shift := d.story_line()
	var held := snapshot()
	check("shift-closes-the-card-like-any-key-and-nothing-moves", after_shift != card and held == start,
		{"line_after_shift": after_shift, "at_open": start, "after_shift": held})
	d.key(KEY_SHIFT, false)

	# 3. The before scene follows, before any room tick, and the Shift did not dash.
	var before_open := await d.wait_story(true, 10)
	var before := d.story_line()
	var at_before := snapshot()
	check("before-scene-opens-after-the-card-before-any-tick", before_open and before.size() == 2
		and before[0] == "Great Wolf" and paused and at_before == start,
		{"line": before, "paused": paused, "at_before": at_before})
	await d.tap(KEY_ESCAPE)
	await d.wait_story(false, 10)
	await d.frames(12)
	var played := snapshot()
	check("the-shift-pressed-on-the-card-never-dashes", absf(float(played.player[0]) - float(start.player[0])) < 0.01,
		{"player_x_at_open": start.player[0], "player_x_12_frames_after_the_scenes": played.player[0]})

	# 4. Second game: 90 frames on the open card with the mouse moved (any key would close it), then Esc skips it.
	room = await new_game_to_boss_room()
	await d.wait_story(true, 10)
	var card2 := d.story_line()
	var start2 := snapshot()
	d.aim(Vector2(200, 200))
	await d.frames(90)
	var still := snapshot()
	check("while-open-90-frames-nothing-moves-and-the-clock-does-not-count", room and card2 == ["Tips", TIPS]
		and still == start2 and paused, {"at_open": start2, "after_90_frames": still})
	d.key(KEY_ESCAPE, true)
	await d.frames(1)
	var skipped := d.story_line() != card2
	d.key(KEY_ESCAPE, false)
	var before2_open := await d.wait_story(true, 10)
	var before2 := d.story_line()
	check("esc-skips-the-card-and-the-before-scene-follows", skipped and before2_open and before2.size() == 2
		and before2[0] == "Great Wolf", {"closed_after_esc": skipped, "next": before2})
	await d.tap(KEY_D)
	await d.tap(KEY_D)
	await d.wait_story(false, 10)
	await d.frames(4)
	check("the-fight-starts-after-both", not paused and d.story_line().is_empty() and d.s.room_ticks > 0,
		{"paused": paused, "room_ticks": d.s.room_ticks})

	Session.end()
	d.free_samplers()
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures > 0 else 0)
