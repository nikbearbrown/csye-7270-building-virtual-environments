extends SceneTree
## A10 probe (scratch, not in the repo): Esc during the great wolf's wind-up through the real loop. Player 360, wolf 500
## (in range at start, as test_boss_rules' hit_telegraph). Esc pressed at sampler tick 20, again at tick 50.
## Records per physics tick: paused, wolf state, the tree's tick_id, the clip position.
class Sampler extends Node:
	var ticks := 0
	var rows: Array = []
	var wolf: GreatWolf
	func _init() -> void:
		process_physics_priority = 1000
		process_mode = Node.PROCESS_MODE_ALWAYS
	func _physics_process(_d: float) -> void:
		rows.append([ticks, get_tree().paused, GreatWolf.State.keys()[wolf.state], wolf.bb.tick_id,
			snappedf(wolf.anim.current_animation_position, 0.0001)])
		if ticks == 20 or ticks == 50:
			for p in [true, false]:
				var ev := InputEventKey.new()
				ev.keycode = KEY_ESCAPE
				ev.physical_keycode = KEY_ESCAPE
				ev.pressed = p
				Input.parse_input_event(ev)
		ticks += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.position.x = 500.0
	room.get_node("Player").position = Vector2(360.0, 327.0)
	root.add_child(room)
	var s := Sampler.new()
	s.wolf = wolf
	root.add_child(s)
	while s.ticks < 110:
		await physics_frame
	var unpaused_tel := 0
	var paused_rows := 0
	var tick_ids_while_paused := {}
	for r in s.rows:
		if r[1]:
			paused_rows += 1
			tick_ids_while_paused[r[3]] = true
		elif r[2] == "TELEGRAPH":
			unpaused_tel += 1
	var runs := []
	for r in s.rows:
		var key := "%s%s" % [r[2], " (paused)" if r[1] else ""]
		if runs.is_empty() or runs[-1][0] != key:
			runs.append([key, r[0], 0])
		runs[-1][2] += 1
	print("RUNS ", JSON.stringify(runs))
	print("ROWS_AROUND_PAUSE ", JSON.stringify(s.rows.slice(18, 24)), " ... ", JSON.stringify(s.rows.slice(48, 56)))
	print("SUMMARY ", JSON.stringify({"paused_rows": paused_rows, "tree_tick_ids_seen_while_paused": tick_ids_while_paused.keys(),
		"unpaused_telegraph_ticks": unpaused_tel, "hud": (room.get_node("UI/HUD") as Control).call("message_text")}))
	quit()
