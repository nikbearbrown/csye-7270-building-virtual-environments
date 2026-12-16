extends SceneTree
## Assignment 10 (CHANGE-BRIEF revisions 2 and 3): the rock hides the player from the great wolf after a hit. The rock
## blocks the wolf's sight even when the wolf's eye is inside it, and stops the wolf's body (layer 7, GreatWolf
## ROCK_STOP_LAYER), so a hit chase that arrives without sight cannot see over or through it.
## Through the real loop of res://game/boss_room.tscn at a pinned rate (run at 30, 60 and 144); seed 9, test_mode.
## Two scenarios, 300 ticks each (the audit's, audit/audit_hide_after_hit.gd):
##   hide_after_hit    player 340 in the open, wolf 560. Cast at tick 2; hold A from tick 8 until the player is at
##                     x <= 250 (behind the rock, which spans x 272-328), then stay.
##   hit_from_hiding   player 255 behind the rock, wolf 560: a jump-shot over the rock (W held from tick 10 to 40, the
##                     cast aimed 50 px above the wolf's feet at tick 28), then stay.
##                     Run 5 (CHANGE-BRIEF revision 5, approved rewrite): was player 265, wolf 500, cast at tick 4; the
##                     rock now stops fireballs, so that cast burst on the rock and nothing was hit.
## Input only through Input.parse_input_event (keys A and W, mouse motion and left clicks), on even ticks; the aim is the
## wolf's position. Reads only: the wolf's read-only getters ai_state and ai_hp, the wolf's and the player's positions
## and the player's HP.
## The rules: after the hit, the wolf chases (R8) and the rock stops it; while the player stays hidden it never starts
## a wind-up (TELEGRAPH) or a lunge, and the player is not hurt; when the hit chase ends (PROVOKED_TICKS, 180 ticks
## after the hit) it patrols.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_boss_rock_sight.gd 60      # also 30 and 144
## Prints one line per assertion, "PASS" or "FAIL", the id and what was observed (JSON); then
## "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const GROUND_TOP := 327.0
const SEED := 9
const LENGTH := 300
const HIDE_X := 250.0
const ROCK_RIGHT := 328.0
const HIDDEN_X := 265.0       # hidden: the player's 14 px body wholly left of the rock (x 272)
const WOLF_LEFT_EDGE := 64.0   # the wolf's body reaches 64 px left of its feet (96 px wide, offset -16)
const SCENARIOS := [
	{"name": "hide_after_hit", "player_x": 340.0, "wolf_x": 560.0, "cast_tick": 2, "hide": true},
	{"name": "hit_from_hiding", "player_x": 255.0, "wolf_x": 560.0, "cast_tick": 28, "hide": false, "jump_tick": 10,
		"aim_dy": -50.0},
]


class Sampler extends Node:
	var ticks := 0
	var rows: Array[Dictionary] = []
	var player: Player
	var wolf: GreatWolf

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		rows.append({"t": ticks, "s": GreatWolf.State.keys()[wolf.ai_state], "hp": wolf.ai_hp,
			"wx": snappedf(wolf.global_position.x, 0.01), "px": snappedf(player.global_position.x, 0.01),
			"php": player.hp})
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


## [[state, first tick, length], ...]
func runs(rows: Array) -> Array:
	var out := []
	for r: Dictionary in rows:
		if out.is_empty() or out.back()[0] != r.s:
			out.append([r.s, r.t, 0])
		out.back()[2] += 1
	return out


func play(sc: Dictionary) -> Array[Dictionary]:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = sc.wolf_x
	var player: Player = room.get_node("Player")
	player.position = Vector2(sc.player_x, GROUND_TOP)
	root.add_child(room)
	var s := Sampler.new()
	s.player = player
	s.wolf = wolf
	root.add_child(s)
	var hiding := false
	var hidden := false
	var last_t := -1
	while s.ticks < LENGTH:
		var t := s.ticks
		if t != last_t:
			last_t = t
			if sc.has("jump_tick") and t == sc.jump_tick:
				key(KEY_W, true)
			elif sc.has("jump_tick") and t == sc.jump_tick + 30:
				key(KEY_W, false)
			if t == sc.cast_tick:
				aim(wolf.global_position + Vector2(0, sc.get("aim_dy", -28.0)))
			elif t == sc.cast_tick + 2:
				click(true)
			elif t == sc.cast_tick + 4:
				click(false)
			if sc.hide and t % 2 == 0:
				if not hiding and not hidden and t >= 8:
					key(KEY_A, true)
					hiding = true
				elif hiding and player.global_position.x <= HIDE_X:
					key(KEY_A, false)
					hiding = false
					hidden = true
		await process_frame
	key(KEY_A, false)
	key(KEY_W, false)
	click(false)
	var rows := s.rows.slice(0, LENGTH)
	room.queue_free()
	s.queue_free()
	await process_frame
	await process_frame
	return rows


func run() -> void:
	for sc: Dictionary in SCENARIOS:
		var rows := await play(sc)
		var n: String = sc.name.replace("_", "-")
		var hit := -1
		for r: Dictionary in rows:
			if r.hp < GreatWolf.MAX_HP:
				hit = r.t
				break
		var hidden_from := -1
		for r: Dictionary in rows:
			if r.t > hit and rows.slice(r.t).all(func(q: Dictionary) -> bool: return q.px <= HIDDEN_X + 0.01):
				hidden_from = r.t
				break
		var obs_runs := runs(rows)
		check(n + "-the-cast-hits-and-the-wolf-chases", hit > 0 and rows[hit].s == "CHASE"
			and rows[hit].hp == GreatWolf.MAX_HP - 1, {"hit_tick": hit, "on": rows[hit].s if hit >= 0 else ""})
		check(n + "-the-player-hides-behind-the-rock-and-stays", hidden_from >= 0 and hidden_from <= 90,
			{"hidden_from": hidden_from, "player_x_end": rows.back().px})
		var after: Array = rows.slice(maxi(hidden_from, 0)) if hidden_from >= 0 else []
		var attacks := after.filter(func(r: Dictionary) -> bool: return r.s == "TELEGRAPH" or r.s == "LUNGE")
		check(n + "-no-wind-up-while-hidden", not after.is_empty() and attacks.is_empty(),
			{"ticks_hidden": after.size(), "first_attack": attacks[0] if not attacks.is_empty() else {},
			"runs": obs_runs})
		var min_wx: float = rows.slice(maxi(hit, 0)).reduce(func(m: float, r: Dictionary) -> float:
			return minf(m, r.wx), INF)
		check(n + "-the-rock-stops-the-wolf", hit > 0 and min_wx - WOLF_LEFT_EDGE >= ROCK_RIGHT - 1.0,
			{"wolf_x_min": min_wx, "body_left_edge_min": min_wx - WOLF_LEFT_EDGE, "rock_right": ROCK_RIGHT})
		check(n + "-the-player-is-not-hurt", rows.back().php == rows[0].php,
			{"player_hp": [rows[0].php, rows.back().php]})
		var patrol := -1
		for r: Dictionary in rows:
			if r.t > hit and r.s == "PATROL":
				patrol = r.t
				break
		var chase_through: bool = hit > 0 and patrol > hit and rows.slice(hit, patrol).all(
			func(r: Dictionary) -> bool: return r.s == "CHASE")
		check(n + "-patrols-when-the-hit-chase-ends", chase_through and patrol - hit == GreatWolf.PROVOKED_TICKS
			and rows.slice(patrol).all(func(r: Dictionary) -> bool: return r.s == "PATROL"),
			{"hit_tick": hit, "patrol_tick": patrol, "ticks_after_hit": patrol - hit if patrol >= 0 else -1,
			"runs": obs_runs})
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
