extends SceneTree
## Assignment 10, run 4 audit (prompt-4 step 5): does hiding behind the rock and shooting as fast as the game allows
## still win against the great wolf, and in how many ticks? Run once before the boss room's doubled fireball interval
## (CHANGE-BRIEF revision 4) and once after; both outputs are kept in logs/a10-run4/.
## An audit, not a test: it records and prints what happened and asserts nothing. It always exits 0.
##
## Scenarios, each up to 900 ticks of res://game/boss_room.tscn (test_mode, seed 9) through the real loop:
##   far_side      player 60 (left of the rock, which spans x 272-328), wolf 500: the rock stops the wolf at x 392.
##   behind_rock   player 265 (against the rock's left face), wolf 500.
##   open_floor    player 360 (right of the rock, in the open), wolf 560: the control, no cover.
## The player never moves. On every frame in which a new physics tick ran, the mouse is moved onto the wolf's body
## centre and the left button flips (pressed, released, pressed...). At 60 and 144 fps that is a click every 2 ticks,
## the fastest a mouse can click; at 30 fps (two ticks per frame) every 4. This stands for the playtest's "holding
## attack": a held button casts once, because the cast reads just-pressed (player.gd _read_cast_pressed).
## Input only through Input.parse_input_event. Reads the wolf's read-only getters (ai_state, ai_hp), positions, the
## player's HP and the player's cast_fired signal (to count casts).
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh ../audit/audit_hide_and_shoot.gd 60
## Prints one SUMMARY line (JSON) per scenario.

const GROUND_TOP := 327.0
const SEED := 9
const LENGTH := 900


class Sampler extends Node:
	var ticks := 0
	var dead_tick := -1
	var first_hp_loss := -1
	var states: Array[String] = []
	var player: Player
	var wolf: GreatWolf
	var start_hp := 0

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		states.append(GreatWolf.State.keys()[wolf.ai_state])
		if dead_tick < 0 and wolf.ai_state == GreatWolf.State.DEAD:
			dead_tick = ticks
		if first_hp_loss < 0 and player.hp < start_hp:
			first_hp_loss = ticks
		ticks += 1


var _casts: Array[int] = []
var _sampler: Sampler


func _initialize() -> void:
	call_deferred("run")


func mouse_to(p: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = p
	motion.global_position = p
	Input.parse_input_event(motion)


func button(p: Vector2, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = p
	ev.global_position = p
	Input.parse_input_event(ev)


func _on_cast(_o: Vector2, _d: Vector2) -> void:
	_casts.append(_sampler.ticks)


func play(sc: Dictionary) -> Dictionary:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = sc.wolf_x
	var player: Player = room.get_node("Player")
	player.position = Vector2(sc.player_x, GROUND_TOP)
	root.add_child(room)
	_sampler = Sampler.new()
	_sampler.player = player
	_sampler.wolf = wolf
	_sampler.start_hp = player.hp
	root.add_child(_sampler)
	_casts.clear()
	player.cast_fired.connect(_on_cast)
	var last_t := -1
	var down := false
	while _sampler.ticks < LENGTH and (_sampler.dead_tick < 0 or _sampler.ticks < _sampler.dead_tick + 2) \
			and player.hp > 0:
		var t := _sampler.ticks
		if t != last_t:
			last_t = t
			var aim := wolf.global_position + Vector2(-16, -28)
			mouse_to(aim)
			down = not down
			button(aim, down)
		await process_frame
	button(Vector2.ZERO, false)
	var gaps := []
	for i in range(1, _casts.size()):
		gaps.append(_casts[i] - _casts[i - 1])
	var out := {"player_x": sc.player_x, "wolf_x": sc.wolf_x, "dead_tick": _sampler.dead_tick,
		"dead_seconds": snappedf(_sampler.dead_tick / float(Engine.physics_ticks_per_second), 0.01) if _sampler.dead_tick >= 0 else -1,
		"wolf_hp_end": wolf.ai_hp, "player_hp_end": player.hp, "first_player_hp_loss_tick": _sampler.first_hp_loss,
		"casts": _casts.size(), "first_cast_ticks": _casts.slice(0, 4), "cast_gaps_seen": _uniq(gaps),
		"wolf_x_end": snappedf(wolf.global_position.x, 0.01), "ticks_run": _sampler.ticks,
		"states": runs(_sampler.states)}
	player.cast_fired.disconnect(_on_cast)
	room.queue_free()
	_sampler.queue_free()
	_sampler = null
	await process_frame
	await process_frame
	return out


func _uniq(a: Array) -> Array:
	var u := []
	for x in a:
		if x not in u:
			u.append(x)
	return u


func runs(states: Array[String]) -> String:
	var out := []
	for i in states.size():
		if out.is_empty() or out.back()[0] != states[i]:
			out.append([states[i], i, 0])
		out.back()[2] += 1
	return ", ".join(out.map(func(x: Array) -> String: return "%s@%d x%d" % x))


func run() -> void:
	var scenarios := [
		["far_side", {"player_x": 60.0, "wolf_x": 500.0}],
		["behind_rock", {"player_x": 265.0, "wolf_x": 500.0}],
		["open_floor", {"player_x": 360.0, "wolf_x": 560.0}],
	]
	for sc: Array in scenarios:
		var out := await play(sc[1])
		print("SUMMARY %s %s" % [sc[0], JSON.stringify(out)])
	print("AUDIT DONE (no assertions)")
	quit(0)
