extends SceneTree
## Assignment 9, B4: the great wolf's debug view (features/boss/great_wolf_debug.gd), through the real loop of
## res://game/boss_room.tscn. It is toggled only by F3 key events through Input.parse_input_event; the player moves by
## key events and casts by mouse events, the same scenarios and fixtures as tests/test_boss_rules.gd (whose output
## gives the expected states: e.g. hit_telegraph TELEGRAPH@0 x20, STAGGER@20 x40, IDLE@60 x1, TELEGRAPH@61 x45 ...).
## Nothing here ticks the tree or calls a decision function, nor the view's own functions.
## A Sampler (process_physics_priority 1000, after the wolf and the view) records each tick what the view shows (leaf,
## its answer, the path, the ray blocked or not), whether it is visible and doing per-tick work, and the wolf's state.
## Checks: off by default (hidden, no per-tick work, nothing shown); F3 turns it on and F3 again off; at chosen ticks
## it shows the leaf (and path) the rules test expects; on every tick it is on, the leaf it shows matches the wolf's
## state; the range circle is 160 px; the ray shows red behind the rock and green in the open.
## From fall-2026/zhefan-z/assignment-9/:
##   ./scripts/run-test.sh test_boss_debug.gd 60      # also 30 and 144
## Prints one line per assertion, "PASS" or "FAIL", the id and what was observed (JSON); then
## "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const GROUND_TOP := 327.0
const SEED := 9
## The leaf the view must show for each state ("IDLE": the pause before a chase on sight, or the tick after an action
## finished). Revision 2026-12-08: Approach became Pause then Chase.
const LEAF_OF := {"TELEGRAPH": ["Telegraph"], "LUNGE": ["Lunge"], "RECOVER": ["Recover"], "STAGGER": ["Stagger"],
	"PATROL": ["Patrol"], "CHASE": ["Chase"], "DEAD": ["Die"], "IDLE": ["Pause", "Recover", "Stagger"]}


class Sampler extends Node:
	var ticks := 0
	var rows: Array[Dictionary] = []
	var wolf: GreatWolf
	var view: Node2D

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		rows.append({"t": ticks, "s": GreatWolf.State.keys()[wolf.state], "leaf": view.shown_leaf,
			"status": view.shown_status, "path": " > ".join(view.shown_path), "blocked": view.shown_ray_blocked,
			"visible": view.visible, "working": view.is_physics_processing() or view.is_processing(),
			"shown_arm": view.shown_armoured, "arm": wolf.armoured})
		ticks += 1


var results: Array[Dictionary] = []
var failures := 0
var wolf: GreatWolf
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


func send(e: Array) -> void:
	match e[0]:
		"key":
			key(e[2], e[3])
		"aim_wolf":
			_mouse = wolf.global_position + Vector2(wolf.facing * float(e[2]), -28.0)
			var motion := InputEventMouseMotion.new()
			motion.position = _mouse
			motion.global_position = _mouse
			Input.parse_input_event(motion)
		"click":
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = e[2]
			ev.position = _mouse
			ev.global_position = _mouse
			Input.parse_input_event(ev)


func f3(t: int) -> Array:
	return [["key", t, KEY_F3, true], ["key", t + 2, KEY_F3, false]]


func play(sc: Dictionary) -> Array:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	wolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = sc.wolf_x
	var player: Player = room.get_node("Player")
	player.position = Vector2(sc.player_x, GROUND_TOP)
	root.add_child(room)
	var sampler := Sampler.new()
	sampler.wolf = wolf
	sampler.view = wolf.get_node("DebugView")
	root.add_child(sampler)
	var pending: Array = sc.events.duplicate()
	pending.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	while sampler.ticks < sc.length:
		while not pending.is_empty() and pending[0][1] <= sampler.ticks:
			send(pending.pop_front())
		await process_frame
	var rows := sampler.rows.slice(0, sc.length)
	key(KEY_D, false)
	key(KEY_F3, false)
	send(["click", 0, false])
	room.queue_free()
	sampler.queue_free()
	await process_frame
	await process_frame
	return rows


func at(rows: Array, t: int) -> Dictionary:
	return rows[t]


func run() -> void:
	Controls.ensure()
	await process_frame
	var casts := [["aim_wolf", 2, 0.0], ["click", 4, true], ["click", 6, false]]
	var sc := {
		"off": {"player_x": 360.0, "wolf_x": 500.0, "length": 90, "events": casts},
		"hit_telegraph": {"player_x": 360.0, "wolf_x": 500.0, "length": 160,
			"events": casts + f3(2) + f3(150)},
		"walk_in": {"player_x": 200.0, "wolf_x": 500.0, "length": 180,
			"events": [["key", 10, KEY_D, true], ["key", 96, KEY_D, false]] + f3(2)},
		"approach": {"player_x": 330.0, "wolf_x": 500.0, "length": 40, "events": f3(0)},
		"behind_rock": {"player_x": 260.0, "wolf_x": 400.0, "length": 80, "events": f3(2)},
	}
	var out := {}
	for name: String in sc:
		out[name] = await play(sc[name])

	var off: Array = out.off
	var ever := off.filter(func(r: Dictionary) -> bool: return r.visible or r.working or r.leaf != "")
	check("off-by-default-hidden-and-idle", ever.is_empty(), {"ticks_shown_or_working": ever.size()})

	var h: Array = out.hit_telegraph
	var on_from := -1
	for r: Dictionary in h:
		if r.visible and r.working:
			on_from = r.t
			break
	check("f3-turns-it-on", on_from > 0 and on_from <= 8, {"on_from_tick": on_from})
	var off_again: bool = not h[159].visible and not h[159].working and h[159].leaf == ""
	check("f3-again-turns-it-off", off_again and h[148].visible, {"tick_148_visible": h[148].visible,
		"tick_159": h[159]})

	var expect := [
		["hit_telegraph", 10, "Telegraph", "RUNNING", "Root > Attack branch > Telegraph"],
		["hit_telegraph", 30, "Stagger", "RUNNING", "Root > Stagger branch > Stagger"],
		["hit_telegraph", 60, "Stagger", "SUCCESS", "Root > Stagger branch > Stagger"],
		["hit_telegraph", 70, "Telegraph", "RUNNING", "Root > Attack branch > Telegraph"],
		["hit_telegraph", 110, "Lunge", "RUNNING", "Root > Attack branch > Lunge"],
		["hit_telegraph", 140, "Recover", "RUNNING", "Root > Attack branch > Recover"],
		["walk_in", 40, "Patrol", "RUNNING", "Root > Patrol"],
		["walk_in", 100, "Telegraph", "RUNNING", "Root > Attack branch > Telegraph"],
		["walk_in", 140, "Lunge", "RUNNING", "Root > Attack branch > Lunge"],
		["walk_in", 170, "Recover", "RUNNING", "Root > Attack branch > Recover"],
		["approach", 5, "Pause", "RUNNING", "Root > Sight chase branch > Pause"],
		["approach", 26, "Chase", "SUCCESS", "Root > Sight chase branch > Chase"],
		["behind_rock", 50, "Patrol", "RUNNING", "Root > Patrol"],
	]
	for e: Array in expect:
		var r := at(out[e[0]], e[1])
		check("%s-tick-%d-shows-%s" % [e[0], e[1], e[2].to_lower()], r.leaf == e[2] and r.status == e[3]
			and r.path == e[4], {"row": r})

	var mismatches := []
	for name: String in ["hit_telegraph", "walk_in", "approach", "behind_rock"]:
		for r: Dictionary in out[name]:
			if r.visible and not r.leaf in LEAF_OF[r.s]:
				mismatches.append({"scenario": name, "row": r})
	check("every-tick-the-leaf-matches-the-state", mismatches.is_empty(), {"mismatches": mismatches.slice(0, 5),
		"count": mismatches.size()})

	# R3 revised: while on, the view shows the armour flag exactly when the wolf has it (hit_telegraph: the stagger at
	# tick 20 arms it until the RECOVER after the next lunge ends, past the view's last tick).
	var shown_on := h.filter(func(r: Dictionary) -> bool: return r.visible)
	var arm_wrong := shown_on.filter(func(r: Dictionary) -> bool: return r.shown_arm != r.arm)
	var arm_ticks := shown_on.filter(func(r: Dictionary) -> bool: return r.shown_arm).size()
	check("shows-the-armour-flag", arm_wrong.is_empty() and arm_ticks > 0 and arm_ticks < shown_on.size(),
		{"ticks_on": shown_on.size(), "ticks_showing_armoured": arm_ticks, "wrong": arm_wrong.slice(0, 3)})

	var w: Array = out.walk_in
	var b: Array = out.behind_rock
	check("ray-red-behind-the-rock-green-in-the-open", w[40].blocked and not w[100].blocked and b[50].blocked,
		{"walk_in_40": w[40].blocked, "walk_in_100": w[100].blocked, "behind_rock_50": b[50].blocked})

	var room: Node = load("res://game/boss_room.tscn").instantiate()
	var view: Node2D = room.get_node("Level/GreatWolf/DebugView")
	check("range-circle-is-160-px", view.circle_radius == 160.0, {"radius": view.circle_radius})
	room.free()

	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
