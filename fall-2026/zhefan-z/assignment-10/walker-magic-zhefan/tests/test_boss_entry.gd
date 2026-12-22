extends SceneTree
## Assignment 9, B1: from level 1's Cleared screen, Enter (or keypad Enter) loads the boss room; nothing else does.
## Every key is a real event through Input.parse_input_event. The walk to the exit is the player's scripted input, as
## tests/test_flow.gd does; one fail goes through player.fail(), as test_flow does too.
## Part 1, test_mode (main records the request instead of changing scene): Enter is ignored during play and after a
## fail; after the clear, Space does not continue, Enter and keypad Enter do; the Cleared screen still says CLEARED and
## adds "Enter: the great wolf" under "R to play again".
## Part 2, the real change (test_mode off, main is the current scene): Enter loads res://game/boss_room.tscn unpaused,
## the player stands at the left, the rock blocks a ray from the right side to the left side and not one on the open
## side, nothing collides with it (the player walks through), and Enter and R do nothing there while the boss is up.
## From fall-2026/zhefan-z/assignment-9/:
##   ./scripts/run-test.sh test_boss_entry.gd 60
## Prints one JSON line per check and "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const GROUND_TOP := 327.0
const BOSS_ROOM := "res://game/boss_room.tscn"
const SIGHT_LAYER := 1 << 5
const WOLF_STOP_LAYER := 1 << 6   # A10, CHANGE-BRIEF revision 3: the rock's body for the great wolf only

var main: Node
var player: Player
var results: Array[Dictionary] = []
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(id: String, passed: bool, observed: Dictionary) -> void:
	results.append({"id": id, "status": "PASS" if passed else "FAIL", "observed": observed})
	if not passed:
		failures += 1
	print(JSON.stringify(results.back()))


func frames(n: int) -> void:
	for i in n:
		await process_frame


func ticks(n: int) -> void:
	for i in n:
		await physics_frame


func tap(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await frames(2)


func fresh(x: float, test_mode := true) -> void:
	if is_instance_valid(main):
		main.queue_free()
		await process_frame
	paused = false
	main = load("res://game/main.tscn").instantiate()
	main.test_mode = test_mode
	root.add_child(main)
	if not test_mode:
		current_scene = main
	player = main.player
	player.use_scripted = true
	player.global_position = Vector2(x, GROUND_TOP)
	(main.get_node("Level/Wolf") as Node).set_physics_process(false)
	await ticks(3)


func walk_to_exit() -> bool:
	player.scripted.move = 1.0
	var n := 0
	while not main.cleared and n < 180:
		await physics_frame
		n += 1
	player.scripted.move = 0.0
	await frames(3)
	return main.cleared


func ray_hits(space: PhysicsDirectSpaceState2D, from: Vector2, to: Vector2) -> String:
	var q := PhysicsRayQueryParameters2D.create(from, to, SIGHT_LAYER | 1)
	var hit := space.intersect_ray(q)
	return "" if hit.is_empty() else str((hit.collider as Node).name)


func run() -> void:
	Controls.ensure()

	# --- Part 1: test_mode ---
	await fresh(200)
	await tap(KEY_ENTER)
	check("enter-ignored-during-play", not main.continue_requested and not main.cleared,
		{"continue_requested": main.continue_requested})

	await fresh(200)
	player.fail("Out of HP")
	await tap(KEY_ENTER)
	check("enter-ignored-after-fail", not main.continue_requested, {"continue_requested": main.continue_requested})

	await fresh(1180)
	var cleared: bool = await walk_to_exit()
	var hud: Control = main.hud
	check("cleared-screen-keeps-cleared-and-adds-the-great-wolf", cleared and hud.message_text() == "CLEARED"
		and hud.sub_text() == "R to play again\nEnter: the great wolf",
		{"cleared": cleared, "text": hud.message_text(), "sub": hud.sub_text()})
	await tap(KEY_SPACE)
	check("space-does-not-continue", not main.continue_requested, {"continue_requested": main.continue_requested})
	await tap(KEY_ENTER)
	check("enter-continues-after-clear", main.continue_requested and not main.restart_requested,
		{"continue_requested": main.continue_requested, "restart_requested": main.restart_requested})

	await fresh(1180)
	await walk_to_exit()
	await tap(KEY_KP_ENTER)
	check("keypad-enter-continues-after-clear", main.continue_requested, {"continue_requested": main.continue_requested})

	# --- Part 2: the real scene change ---
	await fresh(1180, false)
	await walk_to_exit()
	await tap(KEY_ENTER)
	await frames(4)
	var room: Node = current_scene
	var path := room.scene_file_path if room else ""
	check("enter-loads-the-boss-room", path == BOSS_ROOM and not paused and not is_instance_valid(main),
		{"current_scene": path, "paused": paused, "level_1_freed": not is_instance_valid(main)})
	if path != BOSS_ROOM:
		finish()
		return
	var p: Player = room.get_node("Player")
	# B2 put the great wolf in the room; this test is about the room, so the wolf is held still (as test_flow holds
	# the small wolf). Its behaviour is tests/test_boss_rules.gd's.
	var boss := room.get_node_or_null("Level/GreatWolf")
	if boss:
		boss.set_physics_process(false)
	await ticks(20)
	check("player-spawns-at-the-left-on-the-floor", p.is_on_floor() and absf(p.global_position.x - 60.0) < 1.0
		and absf(p.global_position.y - GROUND_TOP) < 1.0, {"pos": p.global_position, "on_floor": p.is_on_floor()})

	var rock := room.get_node("Level/Rock") as StaticBody2D
	# A10, CHANGE-BRIEF revision 3 (approved): the rock is a sight blocker (layer 6) and a body for the great wolf only
	# (layer 7, which only the great wolf masks); the player does not collide with it. Was: layer 32 (sight only), mask 0.
	var boss_mask: int = (room.get_node("Level/GreatWolf") as CollisionObject2D).collision_mask
	check("rock-blocks-sight-and-only-the-great-wolfs-body", rock.collision_layer == (SIGHT_LAYER | WOLF_STOP_LAYER)
		and rock.collision_mask == 0 and (p.collision_mask & WOLF_STOP_LAYER) == 0 and (boss_mask & WOLF_STOP_LAYER) != 0,
		{"layer": rock.collision_layer, "mask": rock.collision_mask, "player_mask": p.collision_mask,
			"great_wolf_mask": boss_mask})
	await physics_frame
	var space := (room as Node2D).get_world_2d().direct_space_state
	var blocked := ray_hits(space, Vector2(450, 273), Vector2(150, 305))
	var open := ray_hits(space, Vector2(450, 273), Vector2(360, 305))
	check("rock-blocks-the-left-side-not-the-open-side", blocked == "Rock" and open == "",
		{"ray_to_x150": blocked, "ray_to_x360": open})

	p.use_scripted = true
	p.scripted.move = 1.0
	await ticks(200)
	p.scripted.move = 0.0
	check("player-walks-through-the-rock", p.global_position.x > 340.0, {"x": p.global_position.x})

	await tap(KEY_ENTER)
	await tap(KEY_R)
	await frames(3)
	check("enter-and-r-do-nothing-in-the-boss-room", current_scene == room and not room.cleared
		and not room.restart_requested, {"scene": current_scene.scene_file_path})
	finish()


func finish() -> void:
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
