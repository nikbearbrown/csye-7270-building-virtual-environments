extends SceneTree
## A10 run 5 probe (not a suite): R8 scenarios under CHANGE-BRIEF revision 5 (the rock stops fireballs). Input only.
## Usage: -- '<json>' where json = {"px": , "wx": , "min_x": (optional), "length": ,
##   "events": [["key", t, "D"|"A"|"W", true|false], ["cast", t, lead, dy], ...]}
## "cast" aims at the wolf + (facing * lead, dy) on tick t, presses on t + 2, releases on t + 4.
## Prints the hits (tick, state before, whether the oracle saw the player), the state runs, the player's HP and x range.

const GROUND_TOP := 327.0
const SIGHT_MASK := (1 << 0) | (1 << 5)


class Sampler extends Node:
	var ticks := 0
	var rows: Array[Dictionary] = []
	var player: Player
	var wolf: GreatWolf

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		var eye := wolf.global_position + Vector2(GreatWolf.EYE.x * wolf.facing, GreatWolf.EYE.y)
		var centre := player.global_position + Vector2(0, -22)
		var q := PhysicsRayQueryParameters2D.create(eye, centre, SIGHT_MASK, [wolf.get_rid()])
		var blocked := not wolf.get_world_2d().direct_space_state.intersect_ray(q).is_empty()
		rows.append({"t": ticks, "s": GreatWolf.State.keys()[wolf.state], "hp": wolf.hp, "x": wolf.global_position.x,
			"px": player.global_position.x, "php": player.hp, "vis": not blocked,
			"dist": wolf.global_position.distance_to(player.global_position)})
		ticks += 1


var _mouse := Vector2.ZERO
const KEYS := {"D": KEY_D, "A": KEY_A, "W": KEY_W}


func _initialize() -> void:
	call_deferred("run")


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func mouse(at: Vector2, button: int) -> void:
	_mouse = at
	if button < 0:
		var m := InputEventMouseMotion.new()
		m.position = at
		m.global_position = at
		Input.parse_input_event(m)
		return
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = button == 1
	ev.position = at
	ev.global_position = at
	Input.parse_input_event(ev)


func play(sc: Dictionary) -> Dictionary:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = 9
	wolf.position.x = sc.wx
	if sc.has("min_x"):
		wolf.min_x = sc.min_x
	var player: Player = room.get_node("Player")
	player.position = Vector2(sc.px, GROUND_TOP)
	root.add_child(room)
	var s := Sampler.new()
	s.player = player
	s.wolf = wolf
	root.add_child(s)
	var pending := []
	for e: Array in sc.events:
		if e[0] == "key":
			pending.append([int(e[1]), "key", KEYS[e[2]], e[3]])
		else:
			pending.append([int(e[1]), "aim", float(e[2]), float(e[3])])
			pending.append([int(e[1]) + 2, "click", true])
			pending.append([int(e[1]) + 4, "click", false])
	pending.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var late := []
	while s.ticks < int(sc.length):
		while not pending.is_empty() and pending[0][0] <= s.ticks:
			var e: Array = pending.pop_front()
			if e[0] != s.ticks:
				late.append(e[0])
			match e[1]:
				"key":
					key(e[2], e[3])
				"aim":
					mouse(wolf.global_position + Vector2(wolf.facing * e[2], e[3]), -1)
				"click":
					mouse(_mouse, 1 if e[2] else 0)
		await process_frame
	var rows := s.rows.slice(0, int(sc.length))
	var hits := []
	var prev := GreatWolf.MAX_HP if not sc.has("hp") else int(sc.hp)
	for r: Dictionary in rows:
		if r.hp < prev and r.t > 0:
			var b: Dictionary = rows[r.t - 1]
			hits.append({"t": r.t, "before": b.s, "on": r.s, "vis_before": b.vis, "dist_before": snappedf(b.dist, 0.1),
				"wolf_x": snappedf(r.x, 0.01), "px": snappedf(r.px, 0.01)})
		prev = r.hp
	var runs := []
	for r: Dictionary in rows:
		if runs.is_empty() or runs.back()[0] != r.s:
			runs.append([r.s, r.t, 0])
		runs.back()[2] += 1
	var seen := rows.filter(func(r: Dictionary) -> bool: return r.vis).map(func(r: Dictionary) -> int: return r.t)
	for k: String in KEYS:
		key(KEYS[k], false)
	mouse(_mouse, 0)
	room.queue_free()
	s.queue_free()
	await process_frame
	await process_frame
	return {"hits": hits, "runs": ", ".join(runs.map(func(x: Array) -> String: return "%s@%d x%d" % x)),
		"php_end": rows.back().php, "first_seen": seen[0] if not seen.is_empty() else -1, "late": late,
		"x_end": snappedf(rows.back().x, 0.01), "px_end": snappedf(rows.back().px, 0.01)}


func run() -> void:
	for a: String in OS.get_cmdline_user_args():
		var sc: Variant = JSON.parse_string(a)
		if sc is Dictionary:
			var out: Dictionary = await play(sc)
			out["sc"] = sc
			print(JSON.stringify(out))
	quit(0)
