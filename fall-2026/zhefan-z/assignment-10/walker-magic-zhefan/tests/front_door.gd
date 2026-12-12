extends RefCounted
## A10 run 3, shared by the front-door tests (preloaded; no global class): key and mouse input through
## Input.parse_input_event, what a player can see (the focused control, the current scene, the story scene's lines,
## the HUD), an input-only route through level 1 and an input-only boss fight.
##
## Timing at --fixed-fps 60: one physics tick per process frame. An event parsed in a process frame is flushed at the
## start of the next one, before that frame's tick.
##
## Ticks. A Sampler (process_physics_priority 1000, pausable like the game) counts:
##   - `ticks`: every unpaused physics tick;
##   - `room_ticks`: unpaused ticks while the boss room is the current scene. The boss room counts its fight time the
##     same way (game/boss_room.gd: fight_tick += 1 in its pausable physics callback), and its great wolf's tree ticks
##     on the same ticks, so a cast scheduled on room tick N lands on the same fight tick whatever was paused before.
## A second Sampler (process_mode ALWAYS) counts `all_ticks`, paused or not.
##
## The level 1 route (probed in run 3, input only, adaptive on the player's and the small wolf's positions):
##   hold D; at x >= 500 press Space and hold it until x >= 540 (over the pit, 520 to 580); once on the floor past
##   x 640 release D; aim at the small wolf (screen coordinates) and click every 20 ticks until its HP is 0; hold D to
##   the exit (x 1236) until the HUD shows CLEARED; release D.
## The boss fight ("slow", Assignment 9's far_shooter, tests/save_fight.gd): the room's default positions (player 60,
## wolf 500; no fixture), a cast every 48 room ticks from room tick 4, aimed at the wolf. The wolf falls on room tick 498
## (8.30 s), as in the save tests (run 4; run 5 below). (Run 4: was every 24 ticks, falling on 282, 4.70 s, before the boss room's fireball
## interval was doubled, CHANGE-BRIEF revision 4.)
## Run 5 (CHANGE-BRIEF revision 5, approved rewrite): the rock stops fireballs, so the casts from x 60 never reach the
## wolf. The fight is now tests/save_fight.gd's "slow" peek recipe from the same default positions: she walks out to
## x 345 and casts every 48 room ticks from room tick 4; during the wolf's armoured TELEGRAPH and its LUNGE she hides at
## x 290 (overlapping the rock), then comes back out. The wolf falls on room tick 727 (12.12 s); was 498 (8.30 s).
## (save_fight.gd's "slow", the same recipe from the same positions, falls on its tick 775: the two schedules no
## longer land on the same tick; the cause was not investigated.)
## fight_slow's frame limit is 1200 (was 900).
## Reads only: positions of the player and the wolves, the small wolf's HP (to know when to stop casting), the great
## wolf's read-only ai_state and ai_armoured, the HUD's visible text, the focus owner, the current scene, the story
## scene's lines.

const BOSS_ROOM := "res://game/boss_room.tscn"
const LEVEL_1 := "res://game/main.tscn"
const TITLE := "res://game/title.tscn"
const END_SCREEN := "res://game/end_screen.tscn"
const GALLERY := "res://game/gallery.tscn"
## Run 4 (CHANGE-BRIEF revision 4, the boss room's fireball interval doubled to 42 ticks): a cast every 48 room ticks
## (was 24, which now loses every other click) and 20 casts (were 12).
const CASTS := 20
const CAST_EVERY := 48
## Run 5: the peek recipe's walking, shared with the save tests.
const Fight := preload("res://tests/save_fight.gd")


class Sampler extends Node:
	var tree: SceneTree
	var ticks := 0
	var room_ticks := 0
	## The room tick (0-based, as the room's fight_tick) on which the great wolf's ai_state was first DEAD; -1 before.
	var dead_room_tick := -1
	var all_ticks := 0
	var always := false
	var _room: Node

	func _init(p_tree: SceneTree, p_always: bool) -> void:
		tree = p_tree
		always = p_always
		process_physics_priority = 1000
		process_mode = Node.PROCESS_MODE_ALWAYS if always else Node.PROCESS_MODE_INHERIT

	func _physics_process(_delta: float) -> void:
		if always:
			all_ticks += 1
			return
		ticks += 1
		var cs := tree.current_scene
		if cs == null or cs.scene_file_path != BOSS_ROOM:
			return
		if cs != _room:   # a new boss room (entered, or restarted): its ticks start again from 0
			_room = cs
			room_ticks = 0
			dead_room_tick = -1
		var wolf := cs.get_node_or_null("Level/GreatWolf") as GreatWolf
		if dead_room_tick < 0 and wolf and wolf.ai_state == GreatWolf.State.DEAD:
			dead_room_tick = room_ticks
		room_ticks += 1


var tree: SceneTree
var s: Sampler
var a: Sampler
var _mouse := Vector2.ZERO


func _init(scene_tree: SceneTree) -> void:
	tree = scene_tree
	s = Sampler.new(tree, false)
	a = Sampler.new(tree, true)
	tree.root.add_child(s)
	tree.root.add_child(a)


func free_samplers() -> void:
	s.queue_free()
	a.queue_free()


# --- Input ---

func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


## Press and release one key, two frames apart, then let two more frames pass.
func tap(code: Key) -> void:
	key(code, true)
	await frames(2)
	key(code, false)
	await frames(2)


func frames(n: int) -> void:
	for i in n:
		await tree.process_frame


func aim(screen_pos: Vector2) -> void:
	_mouse = screen_pos
	var m := InputEventMouseMotion.new()
	m.position = screen_pos
	m.global_position = screen_pos
	Input.parse_input_event(m)


func click(pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = _mouse
	ev.global_position = _mouse
	Input.parse_input_event(ev)


# --- What the player sees ---

func focus_name() -> String:
	var f := tree.root.gui_get_focus_owner()
	return str(f.name) if f else ""


func scene_path() -> String:
	return tree.current_scene.scene_file_path if tree.current_scene else ""


## The story scene open in the current scene, or null.
func story() -> Node:
	return tree.current_scene.get_node_or_null("Story") if tree.current_scene else null


## [speaker, line] of the open story scene, or [] if none is open (or it is closing: its box is hidden).
func story_line() -> Array:
	var st := story()
	if st == null or not st.visible:
		return []
	return [st.speaker_text(), st.line_text()]


## Waits (up to `limit` frames) until the current scene is `path` and has had two frames to start.
func wait_scene(path: String, limit := 30) -> bool:
	for i in limit:
		if scene_path() == path:
			await frames(2)
			return true
		await frames(1)
	return false


## Waits (up to `limit` frames) until a story scene is open (or, with open = false, gone).
func wait_story(open := true, limit := 120) -> bool:
	for i in limit:
		if (story() != null and story().visible) == open:
			return true
		await frames(1)
	return false


func hud() -> Control:
	return tree.current_scene.get_node_or_null("UI/HUD") if tree.current_scene else null


# --- The level 1 route ---

## From level 1's first frame to the HUD's CLEARED, input only. Returns {"cleared": bool, "tick": level tick,
## "player_hp": int}.
func route_level_1(limit := 1500) -> Dictionary:
	var lv := tree.current_scene
	var p: Node2D = lv.get_node("Player")
	var w: Node2D = lv.get_node("Level/Wolf")
	var cam: Camera2D = lv.get_node("Camera2D")
	var start := s.ticks
	var phase := "run"
	var last := -1
	var next_cast := -1
	var holding := false
	while s.ticks - start < limit:
		var t := s.ticks - start
		if t == last:
			await frames(1)
			continue
		last = t
		var wolf_alive: bool = is_instance_valid(w) and w.hp > 0
		match phase:
			"run":
				if not holding:
					key(KEY_D, true)
					holding = true
				if p.global_position.x >= 500.0:
					key(KEY_SPACE, true)
					phase = "air"
			"air":
				if p.global_position.x >= 540.0:
					key(KEY_SPACE, false)
				if p.global_position.x >= 640.0 and p.is_on_floor():
					key(KEY_SPACE, false)
					key(KEY_D, false)
					holding = false
					phase = "shoot" if wolf_alive else "exit"
					next_cast = t + 2
			"shoot":
				if not wolf_alive:
					click(false)
					phase = "exit"
				elif t == next_cast:
					var top_left := cam.get_screen_center_position() - Vector2(320, 180)
					aim(w.global_position + Vector2(0, -16) - top_left)
				elif t == next_cast + 2:
					click(true)
				elif t == next_cast + 4:
					click(false)
					next_cast = t + 20
			"exit":
				if not holding:
					key(KEY_D, true)
					holding = true
				if hud() and str(hud().call("message_text")).begins_with("CLEARED"):
					key(KEY_D, false)
					return {"cleared": true, "tick": t, "player_hp": p.get("hp")}
		await frames(1)
	key(KEY_D, false)
	key(KEY_SPACE, false)
	return {"cleared": false, "tick": s.ticks - start, "player_hp": p.get("hp")}


# --- The boss fight ---

## The "slow" fight in the current boss room, from its first unpaused tick, input only. `pause_at` >= 0: Esc on that room
## tick, and Esc again `pause_for` always-ticks later (the casts are on room ticks, so they wait out the pause).
## Returns {"dead_room_tick", "paused_all_ticks", "player_y_first_ticks" ([min, max] of the player's y over room ticks
## 0-20), "hud_sub", "hud_message"}; dead_room_tick is -1 if the wolf did not fall. Call it before room tick 4 (the
## first cast): while a story scene is open or closing, or in the frame the room starts.
func fight_slow(pause_at := -1, pause_for := 0, limit := 1200) -> Dictionary:
	var room := tree.current_scene
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	var casts := []
	for i in CASTS:
		casts.append(4 + CAST_EVERY * i)
	var last := -1
	var paused_from := -1
	var paused_all := 0
	var resumed := false
	var start_all := a.all_ticks
	var player: Node2D = room.get_node("Player")
	var peeker := Fight.Peek.new(tree)
	var ys := []
	while a.all_ticks - start_all < limit:
		var t := s.room_ticks if s._room == room else 0
		if t != last and t <= 20:
			ys.append(player.global_position.y)
		if s._room == room and s.dead_room_tick >= 0 and t >= s.dead_room_tick + 3:
			break
		if pause_at >= 0 and paused_from < 0 and t == pause_at:
			paused_from = a.all_ticks
			await tap(KEY_ESCAPE)
			continue
		if paused_from >= 0 and not resumed:
			if a.all_ticks - paused_from >= pause_for:
				resumed = true
				paused_all = a.all_ticks - paused_from
				await tap(KEY_ESCAPE)
				continue
			await frames(1)
			continue
		if t != last:
			last = t
			peeker.step(player, wolf)
			for c: int in casts:
				if t == c:
					aim(wolf.global_position + Vector2(0.0, -28.0))
				elif t == c + 2:
					click(true)
				elif t == c + 4:
					click(false)
		await frames(1)
	click(false)
	peeker.release()
	var h := hud()
	return {"dead_room_tick": s.dead_room_tick if s._room == room else -1, "paused_all_ticks": paused_all,
		"player_y_first_ticks": [ys.min(), ys.max()] if not ys.is_empty() else [],
		"hud_sub": str(h.call("sub_text")) if h else "", "hud_message": str(h.call("message_text")) if h else ""}
