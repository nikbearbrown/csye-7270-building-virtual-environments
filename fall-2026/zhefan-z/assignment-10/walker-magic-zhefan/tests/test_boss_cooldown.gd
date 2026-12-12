extends SceneTree
## Assignment 10, run 4 (CHANGE-BRIEF revision 4, prompt-4 step 4): in the boss room the mage's fireball interval is
## doubled and a cue shows when the next fireball is ready; level 1 keeps its interval. Run at 30, 60 and 144.
##
## "Holding fire" here means clicking as fast as a mouse can: a held button casts once, because the cast reads
## just-pressed (player.gd _read_cast_pressed, the A6 SFX-CAST guard), and the first check asserts that. The rapid
## click: on every frame in which a new physics tick ran, the left button flips (pressed, released, ...), so a press
## arrives every 2 ticks at 60 and 144 fps and every 4 at 30 (two ticks per frame).
##
## Scenarios (test_mode, seed 9; the player never moves):
##   boss_far     res://game/boss_room.tscn, player 60, wolf 500 (the rock stops the wolf; she is never hit).
##   boss_open    the boss room, player 360, wolf 560: in the open, the wolf's lunge hits her (knockback).
##   level_1      res://game/main.tscn as it starts.
## Expected interval: the cooldown in physics ticks (0.35 s = 21 at the 60 Hz physics rate, every fps; 0.70 s = 42 in
## the boss room), rounded up to the next press: 22 and 42 at 60 and 144 fps, 24 and 44 at 30.
##
## Reads: positions, the player's HP, the cue's `shows_ready` (what it draws; ui/cast_ready_cue.gd) and the player's
## `cast_fired` signal (the public event the cast sound listens to) to know on which tick a cast happened. Beyond the
## A10 list of what tests read (CLAUDE.md): the cue is new in this run and the prompt asks to test it; a cast has no
## HUD text. Input only through Input.parse_input_event (mouse motion and left button). Calls no game function.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_boss_cooldown.gd 60      # also 30 and 144
## Prints one line per assertion, "PASS" or "FAIL", the id and what was observed (JSON); then
## "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const GROUND_TOP := 327.0
const SEED := 9
const PHYSICS_HZ := 60
const LEVEL_1_TICKS := 21    # 0.35 s
const BOSS_TICKS := 42       # 0.70 s


class Sampler extends Node:
	var ticks := 0
	## Per tick, after every other node: the cue's state (or false when there is no cue) and the player's HP.
	var ready_after: Array[bool] = []
	var hp_after: Array[int] = []
	var cue: CastReadyCue
	var player: Player

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		ready_after.append(cue.shows_ready if cue else false)
		hp_after.append(player.hp)
		ticks += 1


var results: Array[Dictionary] = []
var failures := 0
var _s: Sampler
var _casts: Array[int] = []


func _initialize() -> void:
	call_deferred("run")


func check(id: String, passed: bool, observed: Dictionary) -> void:
	results.append({"id": id, "status": "PASS" if passed else "FAIL"})
	if not passed:
		failures += 1
	print("%s %s %s" % ["PASS" if passed else "FAIL", id, JSON.stringify(observed)])


func button(p: Vector2, pressed: bool) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = p
	motion.global_position = p
	Input.parse_input_event(motion)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = p
	ev.global_position = p
	Input.parse_input_event(ev)


func _on_cast(_o: Vector2, _d: Vector2) -> void:
	_casts.append(_s.ticks)


## Plays `length` ticks of a scene. mode "rapid": the button flips on every frame in which a new tick ran; "hold":
## pressed once at tick 2 and held. Returns the cast ticks, the press ticks (the tick each press arrives on), the cue
## per tick, HP per tick and whether the player has a cue.
func play(scene: String, player_x: float, wolf_x: float, length: int, mode: String) -> Dictionary:
	var room: Node = load(scene).instantiate()
	room.test_mode = true
	var wolf: Node2D = room.get_node_or_null("Level/GreatWolf")
	if wolf:
		wolf.rng_seed = SEED
		wolf.position.x = wolf_x
	var player: Player = room.get_node("Player")
	if player_x > 0.0:
		player.position = Vector2(player_x, GROUND_TOP)
	root.add_child(room)
	_s = Sampler.new()
	_s.player = player
	_s.cue = player.get_node_or_null("CastReadyCue")
	root.add_child(_s)
	_casts.clear()
	player.cast_fired.connect(_on_cast)
	var presses: Array[int] = []
	var down := false
	var last_t := -1
	while _s.ticks < length:
		var t := _s.ticks
		if t != last_t:
			last_t = t
			var aim := (wolf.global_position + Vector2(-16, -28)) if wolf else Vector2(600, 300)
			if mode == "rapid":
				down = not down
				button(aim, down)
				if down:
					presses.append(t)   # flushed at the next frame's start: the first tick of that frame sees it
			elif mode == "hold" and t >= 2 and not down:
				down = true
				button(aim, true)
				presses.append(t)
		await process_frame
	button(Vector2.ZERO, false)
	player.cast_fired.disconnect(_on_cast)
	var out := {"casts": _casts.duplicate(), "presses": presses, "ready": _s.ready_after.duplicate(),
		"hp": _s.hp_after.duplicate(), "has_cue": _s.cue != null}
	room.queue_free()
	_s.queue_free()
	await process_frame
	await process_frame
	return out


func gaps(ticks: Array[int]) -> Array:
	var g := []
	for i in range(1, ticks.size()):
		g.append(ticks[i] - ticks[i - 1])
	return g


## For every press: it cast on its tick exactly when the cue showed ready at the end of the tick before.
func cue_mismatches(o: Dictionary) -> Array:
	var bad := []
	for p: int in o.presses:
		if p < 1 or p >= o.ready.size():
			continue
		var cast: bool = p in o.casts
		var shown: bool = o.ready[p - 1]
		if cast != shown:
			bad.append({"press_tick": p, "cast": cast, "cue_ready_before": shown})
	return bad


func _uniq(a: Array) -> Array:
	var u := []
	for x in a:
		if x not in u:
			u.append(x)
	return u


func expected_gap(cooldown_ticks: int, press_every: int) -> int:
	if press_every <= 0:
		return -1
	return int(ceil(cooldown_ticks / float(press_every))) * press_every


func run() -> void:
	var hold := await play("res://game/boss_room.tscn", 60.0, 500.0, 200, "hold")
	check("holding-the-button-casts-once", hold.casts.size() == 1, {"casts": hold.casts})

	var far := await play("res://game/boss_room.tscn", 60.0, 500.0, 300, "rapid")
	# The press spacing the rate gives (2 ticks at 60 and 144 fps, 4 at 30), read from the presses themselves.
	var press_gaps := gaps(far.presses)
	var press_every: int = press_gaps[0] if not press_gaps.is_empty() else 0
	check("presses-arrive-evenly", press_every > 0 and press_gaps.all(func(g: int) -> bool: return g == press_every),
		{"press_every": press_every, "distinct": _uniq(press_gaps)})
	var boss_gap := expected_gap(BOSS_TICKS, press_every)
	var level_gap := expected_gap(LEVEL_1_TICKS, press_every)
	var far_gaps := gaps(far.casts)
	check("boss-room-rapid-clicks-cast-every-0.70-s", far.casts.size() >= 5
		and far_gaps.all(func(g: int) -> bool: return g == boss_gap),
		{"casts": far.casts, "gaps": far_gaps, "expected_gap": boss_gap, "press_every": press_every,
			"seconds": far_gaps.map(func(g: int) -> float: return snappedf(g / float(PHYSICS_HZ), 0.001))})
	check("boss-room-first-cast-on-the-first-press", not far.casts.is_empty() and not far.presses.is_empty()
		and far.casts[0] == far.presses[0], {"first_cast": far.casts.slice(0, 1), "first_press": far.presses.slice(0, 1)})
	var far_bad := cue_mismatches(far)
	check("boss-room-cue-shows-ready-exactly-when-a-click-casts", far.has_cue and far_bad.is_empty()
		and far.presses.size() >= 50, {"presses": far.presses.size(), "mismatches": far_bad.slice(0, 5)})
	var shown: int = far.ready.count(true)
	check("boss-room-cue-is-ready-between-casts-only-after-the-cooldown", shown > 0
		and _ready_runs_after_casts(far, BOSS_TICKS), {"ready_ticks": shown, "casts": far.casts})

	var open := await play("res://game/boss_room.tscn", 360.0, 560.0, 300, "rapid")
	var hurt_tick := -1
	for i in range(1, open.hp.size()):
		if open.hp[i] < open.hp[i - 1]:
			hurt_tick = i
			break
	var open_bad := cue_mismatches(open)
	# The knockback holds 0.3 s (18 ticks); the cue may turn ready on the 18th, since a click then casts on the next.
	var not_ready_while_hurt: bool = hurt_tick > 0 and not open.ready.slice(hurt_tick, hurt_tick + 17).has(true)
	check("boss-room-knocked-back-the-cue-is-not-ready-and-clicks-do-not-cast", hurt_tick > 0 and open_bad.is_empty()
		and not_ready_while_hurt, {"hurt_tick": hurt_tick, "mismatches": open_bad.slice(0, 5),
			"cue_after_hit": open.ready.slice(hurt_tick, hurt_tick + 20) if hurt_tick > 0 else []})

	var level := await play("res://game/main.tscn", -1.0, 0.0, 160, "rapid")
	var level_gaps := gaps(level.casts)
	check("level-1-interval-unchanged-0.35-s", level.casts.size() >= 5
		and level_gaps.all(func(g: int) -> bool: return g == level_gap),
		{"casts": level.casts, "gaps": level_gaps, "expected_gap": level_gap})
	# Run 6 (CHANGE-BRIEF revision 6, approved rewrite): level 1 now has the cue too (the fireball bar). Was
	# "level-1-has-no-cue" (not level.has_cue); now the same rule the boss room's cue meets.
	var level_bad := cue_mismatches(level)
	check("level-1-cue-shows-ready-exactly-when-a-click-casts", level.has_cue and level_bad.is_empty(),
		{"has_cue": level.has_cue, "mismatches": level_bad.slice(0, 5)})

	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)


## Between two casts the cue first shows not ready, then ready from cooldown - 1 ticks after the first cast on (the
## tick before the cooldown ends, because a click then casts on the next tick), and stays ready until the next cast.
func _ready_runs_after_casts(o: Dictionary, cooldown: int) -> bool:
	for i in range(o.casts.size() - 1):
		var a: int = o.casts[i]
		var b: int = o.casts[i + 1]
		for t in range(a, b):
			var want := t >= a + cooldown - 1
			if o.ready[t] != want:
				return false
	return true
