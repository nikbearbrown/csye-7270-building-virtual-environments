extends SceneTree
## Assignment 10 run 5 (CHANGE-BRIEF revision 5): the rock is a hiding place. Fireballs are stopped by the rock (they
## burst on its face and damage nothing behind it); while the witch overlaps the rock she is drawn behind it and the
## rock turns half transparent, and both return when she leaves. Her movement is unchanged: she walks through it.
## Through the real loop of res://game/boss_room.tscn at a pinned rate (run at 30, 60 and 144); seed 9, test_mode.
## Scenarios (rock collider x 272-328, y 227-327; the witch's body is 14 px wide, so she overlaps it at x 265-335):
##   shoot_through   witch 200 (left of the rock, not overlapping), wolf 500: three casts at the wolf, ticks 4, 52, 100.
##   shoot_behind    witch 300 (overlapping the rock), wolf 500: the same three casts.
##   shoot_edge      witch 322 (her body overlaps the rock's right edge; her staff tip, 11 px ahead, is outside it),
##                   wolf 500: the same three casts. The shot's path from her body crosses the rock, so it bursts on the
##                   rock's right face (x 328) and does not reach the wolf (found in run 5: without this she could shoot
##                   from hiding).
##   open_floor      witch 360 (right of the rock), wolf 500: one cast at tick 4. The control: the same cast hits.
##   walk_in_out     witch 200, wolf 500: hold D until x >= 296, release, wait 40 ticks; hold A until x <= 220,
##                   release, wait 40 ticks. She stays on the rock's left side, out of the wolf's sight.
## Input only through Input.parse_input_event (keys A and D, mouse motion and left clicks), on even ticks; the aim is the
## wolf's position. Reads: the wolf's read-only ai_hp; the wolf's and the player's positions; the fireballs and impact
## effects in the room (their positions, which is where they are drawn); and, because prompt-5 step 3 asks this test to
## check the drawn result, the rock's drawn opacity and draw order: Level/Rock/Look's modulate.a and z_index against
## the player's z_index (the Level node comes before Player in the tree, so at equal z she is drawn in front).
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_rock_hiding.gd 60      # also 30 and 144
## Prints one line per assertion, "PASS" or "FAIL", the id and what was observed (JSON); then
## "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const GROUND_TOP := 327.0
const SEED := 9
const ROCK_LEFT := 272.0
const ROCK_RIGHT := 328.0
## The impact is placed where the physics ray from the fireball's last position meets the rock; Godot reports that point
## 0.7-0.95 px outside the 56 px rectangle (measured, run 5), so "on the face" allows 1.5 px either side.
const FACE_TOLERANCE := 1.5
const IMPACT_SCENE := "res://effects/fireball_impact.tscn"
const SHOTS := [
	{"name": "shoot_through", "player_x": 200.0, "wolf_x": 500.0, "casts": [4, 52, 100], "length": 200},
	{"name": "shoot_behind", "player_x": 300.0, "wolf_x": 500.0, "casts": [4, 52, 100], "length": 200},
	{"name": "shoot_edge", "player_x": 322.0, "wolf_x": 500.0, "casts": [4, 52, 100], "length": 200},
	{"name": "open_floor", "player_x": 360.0, "wolf_x": 500.0, "casts": [4], "length": 80},
]


class Sampler extends Node:
	var ticks := 0
	var room: Node
	var player: Player
	var wolf: GreatWolf
	var max_hp_lost := 0
	var fireball_max_x := -INF
	var fireballs_seen := {}
	var impacts: Array[Vector2] = []
	var _impacts_seen := {}

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		max_hp_lost = maxi(max_hp_lost, GreatWolf.MAX_HP - wolf.ai_hp)
		for c in room.get_children():
			if c is Fireball:
				fireballs_seen[c.get_instance_id()] = true
				fireball_max_x = maxf(fireball_max_x, (c as Node2D).global_position.x)
			elif c.scene_file_path == IMPACT_SCENE and not _impacts_seen.has(c.get_instance_id()):
				_impacts_seen[c.get_instance_id()] = true
				impacts.append((c as Node2D).global_position)
		ticks += 1


var results: Array[Dictionary] = []
var failures := 0
var _mouse := Vector2.ZERO


func _initialize() -> void:
	call_deferred("run")


func check(id: String, passed: bool, observed: Dictionary) -> void:
	results.append({"id": id, "status": "PASS" if passed else "FAIL"})
	if not passed:
		failures += 1
	print("%s %s %s" % ["PASS" if passed else "FAIL", id, JSON.stringify(observed)])


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func aim(at: Vector2) -> void:
	_mouse = at
	var motion := InputEventMouseMotion.new()
	motion.position = _mouse
	motion.global_position = _mouse
	Input.parse_input_event(motion)


func click(pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = _mouse
	ev.global_position = _mouse
	Input.parse_input_event(ev)


func setup(player_x: float, wolf_x: float) -> Sampler:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = wolf_x
	var player: Player = room.get_node("Player")
	player.position = Vector2(player_x, GROUND_TOP)
	root.add_child(room)
	var s := Sampler.new()
	s.room = room
	s.player = player
	s.wolf = wolf
	root.add_child(s)
	return s


func teardown(s: Sampler) -> void:
	key(KEY_A, false)
	key(KEY_D, false)
	click(false)
	s.room.queue_free()
	s.queue_free()
	await process_frame
	await process_frame


func shoot(sc: Dictionary) -> Dictionary:
	var s := setup(sc.player_x, sc.wolf_x)
	var last_t := -1
	while s.ticks < sc.length:
		var t := s.ticks
		if t != last_t:
			last_t = t
			for c: int in sc.casts:
				if t == c - 2:
					aim(s.wolf.global_position + Vector2(0, -28))
				elif t == c:
					click(true)
				elif t == c + 2:
					click(false)
		await process_frame
	var out := {"casts": s.fireballs_seen.size(), "hp_lost": s.max_hp_lost,
		"fireball_max_x": snappedf(s.fireball_max_x, 0.01),
		"impacts": s.impacts.map(func(p: Vector2) -> Array: return [snappedf(p.x, 0.01), snappedf(p.y, 0.01)])}
	await teardown(s)
	return out


func look_state(s: Sampler) -> Dictionary:
	var look: Node2D = s.room.get_node("Level/Rock/Look")
	return {"x": snappedf(s.player.global_position.x, 0.01), "alpha": snappedf(look.modulate.a, 0.001),
		"rock_z": look.z_index, "player_z": s.player.z_index}


func walk() -> Dictionary:
	var s := setup(200.0, 500.0)
	var phase := "settle"
	var wait_until := 10
	var last_t := -1
	var out := {}
	while phase != "done" and s.ticks < 600:
		var t := s.ticks
		if t != last_t and t % 2 == 0:
			last_t = t
			match phase:
				"settle":
					if t >= wait_until:
						out["before"] = look_state(s)
						key(KEY_D, true)
						phase = "in"
				"in":
					if s.player.global_position.x >= 296.0:
						key(KEY_D, false)
						wait_until = t + 40
						phase = "hide"
				"hide":
					if t >= wait_until:
						out["hiding"] = look_state(s)
						key(KEY_A, true)
						phase = "out"
				"out":
					if s.player.global_position.x <= 220.0:
						key(KEY_A, false)
						wait_until = t + 40
						phase = "after"
				"after":
					if t >= wait_until:
						out["after"] = look_state(s)
						phase = "done"
		await process_frame
	out["phase"] = phase
	await teardown(s)
	return out


func run() -> void:
	var shots := {}
	for sc: Dictionary in SHOTS:
		shots[sc.name] = await shoot(sc)
	var thr: Dictionary = shots.shoot_through
	check("shoot-through-the-rock-does-not-reach-the-wolf", thr.casts == 3 and thr.hp_lost == 0
		and thr.fireball_max_x <= ROCK_LEFT + 5.0, thr)
	var on_face: bool = thr.impacts.size() == 3 and thr.impacts.all(func(p: Array) -> bool:
		return absf(p[0] - ROCK_LEFT) <= FACE_TOLERANCE)
	check("shoot-through-bursts-on-the-rock-face", on_face, {"impacts": thr.impacts, "face_x": ROCK_LEFT})
	var beh: Dictionary = shots.shoot_behind
	check("shoot-from-behind-the-rock-does-not-reach-the-wolf", beh.casts == 3 and beh.hp_lost == 0
		and beh.fireball_max_x <= ROCK_RIGHT, beh)
	var edg: Dictionary = shots.shoot_edge
	var edge_face: bool = edg.impacts.size() == 3 and edg.impacts.all(func(p: Array) -> bool:
		return absf(p[0] - ROCK_RIGHT) <= FACE_TOLERANCE)
	check("shoot-from-the-rock-edge-bursts-on-its-face-and-does-not-reach-the-wolf", edg.casts == 3
		and edg.hp_lost == 0 and edge_face, edg.merged({"face_x": ROCK_RIGHT}))
	var opn: Dictionary = shots.open_floor
	check("control-the-same-cast-from-the-open-floor-hits", opn.casts == 1 and opn.hp_lost == 1, opn)
	var w := await walk()
	var ok_phases: bool = w.phase == "done"
	check("walk-in-and-out-movement-unchanged", ok_phases, {"phase": w.phase, "hiding": w.get("hiding", {}),
		"after": w.get("after", {})})
	if not ok_phases:
		print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
		quit(1)
		return
	var before: Dictionary = w.before
	var hiding: Dictionary = w.hiding
	var after: Dictionary = w.after
	check("before-the-rock-is-opaque-and-behind-her", is_equal_approx(before.alpha, 1.0)
		and before.rock_z <= before.player_z, before)
	check("while-she-overlaps-it-the-rock-is-half-transparent", absf(hiding.alpha - 0.5) <= 0.05, hiding)
	check("while-she-overlaps-it-she-is-drawn-behind-the-rock", hiding.rock_z > hiding.player_z, hiding)
	check("after-she-leaves-the-rock-is-opaque-again", is_equal_approx(after.alpha, 1.0), after)
	check("after-she-leaves-she-is-drawn-in-front-again", after.rock_z <= after.player_z, after)
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
