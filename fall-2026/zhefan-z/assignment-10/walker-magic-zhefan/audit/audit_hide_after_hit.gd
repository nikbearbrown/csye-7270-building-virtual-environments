extends SceneTree
## Assignment 10 audit (CHANGE-BRIEF.md section 7, "the gap my Assignment 9 tests do not cover"): what the great wolf
## does when the player hits it and then hides behind the rock, and when a player stands exactly 160 px away.
## An audit, not a test: it records and prints what happened and asserts nothing. It always exits 0.
##
## The prediction under audit (Zhefan's, section 7): the wolf chases on the hit (R8) without line of sight, reaches the
## rock, is within 160 px but not "visible", so the attack branch never fires; it stands at or on the player for the rest
## of the 180 ticks without attacking or patrolling.
##
## Scenarios, each 300 ticks of res://game/boss_room.tscn (test_mode, seed 9) through the real loop:
##   hide_after_hit     player 340 in the open, wolf 560 (220 px, visible). Cast at tick 2; hold A from tick 8 until the
##                      player is at x <= 250 (behind the rock, which spans x 272-328), then stay.
##   hit_from_hiding    player 265 behind the rock, wolf 500 (A9's hit_behind_rock): cast at tick 4, stay.
##   at_160             player 340, wolf 500: 160 px apart along x, visible, no input.
## Input only through Input.parse_input_event (keys A, mouse motion and left click), on even ticks. Reads only the
## wolf's read-only getters (ai_state, ai_hp), its facing (to place the oracle's eye, as test_boss_rules does), the
## positions and the player's HP. The oracle ray is the rules test's: eye to the player's centre against the world and
## the rock.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh ../audit/audit_hide_after_hit.gd 60
## Prints, per scenario: one ROW line per tick, the state runs, and a SUMMARY line (JSON).

const GROUND_TOP := 327.0
const SEED := 9
const SIGHT_MASK := (1 << 0) | (1 << 5)
const LENGTH := 300
const HIDE_X := 250.0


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
		rows.append({"t": ticks, "s": GreatWolf.State.keys()[wolf.ai_state], "hp": wolf.ai_hp,
			"wx": snappedf(wolf.global_position.x, 0.01), "px": snappedf(player.global_position.x, 0.01),
			"php": player.hp, "dist": snappedf(wolf.global_position.distance_to(player.global_position), 0.0001),
			"vis": not blocked})
		ticks += 1


var room: Node
var wolf: GreatWolf
var player: Player
var _mouse := Vector2.ZERO


func _initialize() -> void:
	call_deferred("run")


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func aim_and_click(lead: float, pressed: bool, aim: bool) -> void:
	if aim:
		_mouse = wolf.global_position + Vector2(wolf.facing * lead, -28.0)
		var motion := InputEventMouseMotion.new()
		motion.position = _mouse
		motion.global_position = _mouse
		Input.parse_input_event(motion)
		return
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = _mouse
	ev.global_position = _mouse
	Input.parse_input_event(ev)


func play(sc: Dictionary) -> Array[Dictionary]:
	room = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	wolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = sc.wolf_x
	player = room.get_node("Player")
	player.position = Vector2(sc.player_x, GROUND_TOP)
	root.add_child(room)
	var s := Sampler.new()
	s.player = player
	s.wolf = wolf
	root.add_child(s)
	var cast_tick: int = sc.get("cast_tick", -1)
	var hiding := false
	var hidden := false
	while s.ticks < LENGTH:
		var t := s.ticks
		if cast_tick >= 0:
			if t == cast_tick:
				aim_and_click(sc.get("lead", 0.0), false, true)
			elif t == cast_tick + 2:
				aim_and_click(0.0, true, false)
			elif t == cast_tick + 4:
				aim_and_click(0.0, false, false)
		if sc.get("hide", false) and t % 2 == 0:
			if not hiding and not hidden and t >= 8:
				key(KEY_A, true)
				hiding = true
			elif hiding and player.global_position.x <= HIDE_X:
				key(KEY_A, false)
				hiding = false
				hidden = true
		await process_frame
	key(KEY_A, false)
	aim_and_click(0.0, false, false)
	var rows := s.rows.slice(0, LENGTH)
	room.queue_free()
	s.queue_free()
	await process_frame
	await process_frame
	return rows


func runs(rows: Array) -> String:
	var out := []
	for r: Dictionary in rows:
		if out.is_empty() or out.back()[0] != r.s:
			out.append([r.s, r.t, 0])
		out.back()[2] += 1
	return ", ".join(out.map(func(x: Array) -> String: return "%s@%d x%d" % x))


func summarize(name: String, rows: Array) -> Dictionary:
	var hit := -1
	for i in range(1, rows.size()):
		if rows[i].hp < rows[i - 1].hp:
			hit = i
			break
	var first_160 := -1
	var in_range_unseen := 0
	var within_72 := 0
	var chase_toggles := 0
	var chase_moving_prev := -1
	var attacked_after_hit := -1
	var patrolled_after_hit := -1
	for i in rows.size():
		var r: Dictionary = rows[i]
		if r.dist <= 160.0 and first_160 < 0:
			first_160 = i
		if r.dist <= 160.0 and not r.vis:
			in_range_unseen += 1
		if r.dist <= 72.0:
			within_72 += 1
		if i > 0 and r.s == "CHASE" and rows[i - 1].s == "CHASE":
			var moving := 1 if r.wx != rows[i - 1].wx else 0
			if chase_moving_prev >= 0 and moving != chase_moving_prev:
				chase_toggles += 1
			chase_moving_prev = moving
		else:
			chase_moving_prev = -1
		if hit >= 0 and i >= hit and i < hit + 180:
			if r.s in ["TELEGRAPH", "LUNGE"] and attacked_after_hit < 0:
				attacked_after_hit = i
			if r.s == "PATROL" and patrolled_after_hit < 0:
				patrolled_after_hit = i
	var last: Dictionary = rows.back()
	var window := rows.slice(hit, mini(hit + 180, rows.size())) if hit >= 0 else []
	var stood_by := window.filter(func(r: Dictionary) -> bool: return r.s == "CHASE" and r.dist <= 72.0).size()
	return {"scenario": name, "tick0_distance": rows[0].dist, "tick0_visible": rows[0].vis, "hit_tick": hit,
		"first_tick_within_160": first_160, "ticks_within_160_not_visible": in_range_unseen,
		"ticks_within_72": within_72, "chase_speed_toggles": chase_toggles,
		"first_attack_within_180_of_hit": attacked_after_hit, "first_patrol_within_180_of_hit": patrolled_after_hit,
		"ticks_standing_by_in_chase_within_180_of_hit": stood_by,
		"player_hp_end": last.php, "wolf_hp_end": last.hp, "end": {"s": last.s, "wx": last.wx, "px": last.px,
			"dist": last.dist, "vis": last.vis}}


func run() -> void:
	var scenarios := [
		["hide_after_hit", {"player_x": 340.0, "wolf_x": 560.0, "cast_tick": 2, "hide": true}],
		["hit_from_hiding", {"player_x": 265.0, "wolf_x": 500.0, "cast_tick": 4, "lead": 30.0}],
		["at_160", {"player_x": 340.0, "wolf_x": 500.0}],
	]
	for sc: Array in scenarios:
		var rows := await play(sc[1])
		print("== %s %s" % [sc[0], JSON.stringify(sc[1])])
		for r: Dictionary in rows:
			print("ROW %s %s" % [sc[0], JSON.stringify(r)])
		print("RUNS %s %s" % [sc[0], runs(rows)])
		var summary := summarize(sc[0], rows)
		if sc[0] != "at_160":
			var h: int = summary.hit_tick
			summary["prediction_held"] = h >= 0 and summary.first_attack_within_180_of_hit < 0 \
				and summary.first_patrol_within_180_of_hit < 0 and summary.ticks_standing_by_in_chase_within_180_of_hit > 0
		print("SUMMARY %s" % JSON.stringify(summary))
	print("AUDIT DONE (no assertions)")
	quit(0)
