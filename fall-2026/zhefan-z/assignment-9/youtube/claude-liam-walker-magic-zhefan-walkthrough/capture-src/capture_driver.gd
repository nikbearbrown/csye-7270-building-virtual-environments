extends SceneTree
## Film capture driver (agent), for an ISOLATED copy of walker-magic-zhefan; never added to the game itself.
## Plays one take of the real boss room, res://game/boss_room.tscn (the scene Enter loads from level 1's Cleared
## screen), through the normal input path only: key events, mouse motion and mouse clicks through
## Input.parse_input_event, as tests/test_boss_rules.gd does. It never ticks the tree, calls a decision, transition
## or damage function, or moves anything after the first tick.
## Fixtures before the first tick, as in the rules test (disclosed in CAPTURE.md): the player's and the wolf's start
## x, the wolf's rng_seed, and room.test_mode = true (a fail or a restart does not reload the scene under the take).
## Run with Movie Maker on a windowed build to record frames; headless to rehearse.
##   godot --path <copy> --script res://capture_driver.gd --write-movie <out>.avi --fixed-fps 60 \
##         --resolution 3840x2160 -- <take> <out_dir>
## Writes <out_dir>/<take>-inputs.jsonl (every input sent, with its tick) and <out_dir>/<take>-ticks.jsonl (one row
## per physics tick: the wolf's state, HP, x, armour, clip, debug view shown/leaf; the player's x, y and HP), then
## checks the take shows what it is for and quits 1 if not. Reaching the end of the take is not success by itself.

const GROUND_TOP := 327.0
const SEED := 9
## sight-chase-lunge-hit: the cast tick, chosen from a headless rehearsal's tick log (CAPTURE.md), and the length.
const LUNGE_HIT_CAST := 74
const LUNGE_HIT_LEN := 150

var take := ""
var out_dir := ""
var room: Node
var wolf: GreatWolf
var player: Player
var rows: Array[Dictionary] = []
var inputs: Array[Dictionary] = []
var _mouse := Vector2.ZERO


class Sampler extends Node:
	var on_tick: Callable

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		on_tick.call()


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	take = args[0] if args.size() > 0 else ""
	out_dir = args[1] if args.size() > 1 else "user://"
	call_deferred("run")


## The takes. Ticks count from the room's first physics tick. A cast = aim at t, press at t + 2, release at t + 4.
func takes() -> Dictionary:
	var far := []
	for i in 12:
		far.append_array(cast_at(4 + 24 * i))
	return {
		# Scenario 2 then 1: behind the rock (out of sight), the debug view on, then walking out into the open and
		# into range: the ray turns from red to green, the leaf from Patrol to Telegraph, the red wind-up, the lunge.
		"walk-in": {"player_x": 200.0, "wolf_x": 500.0, "length": 300, "events": [
			["key", 6, KEY_F3, true], ["key", 8, KEY_F3, false],
			["key", 40, KEY_D, true], ["key", 126, KEY_D, false]]},
		# Scenario 1: in range in the open; the red wind-up, a fireball that staggers it, the gold (armoured)
		# wind-up, and a jump away from the armoured lunge.
		# The jump away: A (walk left, away from the wolf) held from tick 66 to 140, Space (jump) from 100 to 130.
		"red-gold-jump": {"player_x": 360.0, "wolf_x": 500.0, "length": 180, "events": [
			["key", 0, KEY_F3, true], ["key", 2, KEY_F3, false]] + cast_at(4) + [
			["key", 66, KEY_A, true], ["key", 140, KEY_A, false],
			["key", 100, KEY_SPACE, true], ["key", 130, KEY_SPACE, false]]},
		# The playtest's far side: a still player 440 px away casting on every cooldown; the hit starts the chase.
		"far-hit-chase": {"player_x": 60.0, "wolf_x": 500.0, "length": 320, "events": [
			["key", 0, KEY_F3, true], ["key", 2, KEY_F3, false]] + far},
		# R6 revised and R4: a still player in sight but beyond 160 px; the seeded pause, the chase, the red wind-up,
		# then a fireball that lands during the LUNGE: it costs HP but the lunge runs its 24 ticks and hits the player.
		"sight-chase-lunge-hit": {"player_x": 380.0, "wolf_x": 600.0, "length": LUNGE_HIT_LEN, "events": [
			["key", 0, KEY_F3, true], ["key", 2, KEY_F3, false]] + cast_at(LUNGE_HIT_CAST)},
	}



func cast_at(t: int, lead := 0.0) -> Array:
	return [["aim_wolf", t, lead], ["click", t + 2, true], ["click", t + 4, false]]


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func send(e: Array, tick: int) -> void:
	var rec := {"tick": tick, "action": e[0]}
	match e[0]:
		"key":
			key(e[2], e[3])
			rec["key"] = OS.get_keycode_string(e[2])
			rec["pressed"] = e[3]
		"aim_wolf":
			# The aim point in the game's 640x360 canvas, sent in window pixels: in a scaled window (the 4K
			# capture) the root viewport maps events back through its stretch transform.
			var aim := wolf.global_position + Vector2(wolf.facing * float(e[2]), -28.0)
			_mouse = root.get_final_transform() * aim
			# A real window reads the aim from the OS cursor (get_global_mouse_position), not from parsed events,
			# so the cursor itself is moved there (Zhefan approved this for the capture, 2026-12-09); it is put
			# back where it was when the take ends. Headless, the parsed motion below is what the game reads.
			Input.warp_mouse(_mouse)
			var motion := InputEventMouseMotion.new()
			motion.position = _mouse
			motion.global_position = _mouse
			Input.parse_input_event(motion)
			rec["aim_canvas"] = [snappedf(aim.x, 0.01), snappedf(aim.y, 0.01)]
			rec["mouse_window"] = [snappedf(_mouse.x, 0.01), snappedf(_mouse.y, 0.01)]
		"click":
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = e[2]
			ev.position = _mouse
			ev.global_position = _mouse
			Input.parse_input_event(ev)
			rec["button"] = "left"
			rec["pressed"] = e[2]
	inputs.append(rec)


func sample() -> void:
	var dbg := wolf.get_node_or_null("DebugView")
	var row := {"t": rows.size(), "s": GreatWolf.State.keys()[wolf.state], "hp": wolf.hp,
		"x": snappedf(wolf.global_position.x, 0.01), "arm": wolf.armoured, "clip": str(wolf.anim.current_animation),
		"px": snappedf(player.global_position.x, 0.01), "py": snappedf(player.global_position.y, 0.01),
		"php": player.hp, "mouse": [snappedf(player.get_global_mouse_position().x, 0.1), snappedf(player.get_global_mouse_position().y, 0.1)],
		"debug": dbg != null and dbg.visible,
		"leaf": str(dbg.shown_leaf) if dbg else "", "ray_blocked": bool(dbg.shown_ray_blocked) if dbg else false}
	rows.append(row)


func run() -> void:
	Controls.ensure()
	var cursor_was := DisplayServer.mouse_get_position()
	var all := takes()
	if not all.has(take):
		printerr("unknown take '%s'; takes: %s" % [take, ", ".join(all.keys())])
		quit(2)
		return
	var sc: Dictionary = all[take]
	room = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	wolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = sc.wolf_x
	player = room.get_node("Player")
	player.position = Vector2(sc.player_x, GROUND_TOP)
	root.add_child(room)
	var sampler := Sampler.new()
	sampler.on_tick = sample
	root.add_child(sampler)
	var pending: Array = sc.events.duplicate()
	pending.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	var late := 0
	while rows.size() < sc.length:
		while not pending.is_empty() and pending[0][1] <= rows.size():
			var e: Array = pending.pop_front()
			if e[1] != rows.size():
				late += 1
			send(e, rows.size())
		await process_frame
	Input.warp_mouse(Vector2(cursor_was - DisplayServer.window_get_position()))
	key(KEY_D, false)
	key(KEY_A, false)
	key(KEY_SPACE, false)
	var r := rows.slice(0, sc.length)
	var ok := late == 0 and judge(r)
	write_logs(r)
	print("TAKE %s: %s | %s | late inputs %d" % [take, "OK" if ok else "FAIL", runs_text(r), late])
	quit(0 if ok else 1)


## What each take must show, from its own tick log.
func judge(r: Array) -> bool:
	var s := runs(r)
	var states := s.map(func(x: Array) -> String: return x[0])
	var debug_on: bool = r.slice(12).all(func(x: Dictionary) -> bool: return x.debug)
	match take:
		"walk-in":
			return debug_on and states.slice(0, 2) == ["PATROL", "TELEGRAPH"] and "LUNGE" in states \
				and "RECOVER" in states
		"red-gold-jump":
			var stag: int = states.find("STAGGER")
			var gold := r.filter(func(x: Dictionary) -> bool: return x.s == "TELEGRAPH" and x.arm)
			var lunge := r.filter(func(x: Dictionary) -> bool: return x.s == "LUNGE" and x.arm)
			var hp_before: int = gold[0].php if not gold.is_empty() else -1
			var after: Array = r.filter(func(x: Dictionary) -> bool: return x.s == "RECOVER" and x.arm)
			var dodged: bool = not lunge.is_empty() and not after.is_empty() and after.back().php == hp_before
			return debug_on and states[0] == "TELEGRAPH" and stag == 1 and gold.size() == 45 and dodged
		"far-hit-chase":
			return debug_on and states[0] == "PATROL" and states[1] == "CHASE" and "DEAD" in states
		"sight-chase-lunge-hit":
			# The pause (IDLE) and the chase come before the first TELEGRAPH; the wolf loses HP during a LUNGE that
			# still lasts 24 ticks; the player loses 2 HP.
			var tel: int = states.find("TELEGRAPH")
			var lunges := s.filter(func(x: Array) -> bool: return x[0] == "LUNGE")
			var lunge_rows := r.filter(func(x: Dictionary) -> bool: return x.s == "LUNGE")
			var first_lunge: int = lunge_rows[0].t if not lunge_rows.is_empty() else 0
			var hit_in_lunge: bool = first_lunge > 0 and lunge_rows.back().hp < r[first_lunge - 1].hp \
				and not "STAGGER" in states
			return debug_on and tel > 0 and "IDLE" in states.slice(0, tel) and "CHASE" in states.slice(0, tel) \
				and not lunges.is_empty() and lunges[0][2] == 24 and hit_in_lunge and r.back().php == 3
	return false


func runs(r: Array) -> Array:
	var out := []
	for x: Dictionary in r:
		if out.is_empty() or out.back()[0] != x.s:
			out.append([x.s, x.t, 0])
		out.back()[2] += 1
	return out


func runs_text(r: Array) -> String:
	return ", ".join(runs(r).map(func(x: Array) -> String: return "%s@%d x%d" % x))


func write_logs(r: Array) -> void:
	var f := FileAccess.open(out_dir.path_join("%s-inputs.jsonl" % take), FileAccess.WRITE)
	for e: Dictionary in inputs:
		f.store_line(JSON.stringify(e))
	f.close()
	var g := FileAccess.open(out_dir.path_join("%s-ticks.jsonl" % take), FileAccess.WRITE)
	for x: Dictionary in r:
		g.store_line(JSON.stringify(x))
	g.close()
