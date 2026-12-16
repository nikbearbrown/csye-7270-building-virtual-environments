extends SceneTree
## Assignment 10 (CHANGE-BRIEF revision 2026-12-12 "Hysteresis"): the great wolf's chase stops once within 60 px and
## starts again only beyond 72 px, so a player held between 60 and 72 px cannot switch it on and off tick by tick.
## Through the real loop of res://game/boss_room.tscn at a pinned rate (run at 30, 60 and 144); seed 9, test_mode.
##
## Fixtures, before the first tick: wolf 420, player 560 (140 px, in sight, on the open floor right of the rock), and the
## player's `invulnerable` set to 30 s.
## Run 3 (CHANGE-BRIEF revisions 2 and 3): moved 40 px right from wolf 380 / player 520. At 380 the wolf's body (x 316-412)
## overlapped the rock, which now stops it, and its eye (x 322 facing left) started inside the rock, which now blocks its
## sight from inside. At 420 neither is in the rock. The fixture below is accepted as a test fixture in revision 2.
## Why the fixture: in sight and within 160 px the wolf attacks instead of chasing, unless "Lunge ready?" fails, which
## it does only while the player blinks after a hit. The first run's audit (audit/audit_hide_after_hit.gd) found that
## behind the rock the wolf sees the player before it gets within 72 px, so a chase between 60 and 72 px happens in play
## only in that blink. The fixture holds the blink open; it is not a decision function and nothing else is written.
##
## The player moves only by key events (D away from the wolf, A toward it) through Input.parse_input_event, decided once
## per tick, on even ticks, from the last sampled row:
##   1. wait until the wolf holds (CHASE, the same x for two ticks);
##   2. D until 62 px or more (the player coasts on a few px after release);
##   3. after 20 ticks, A for 4 ticks (toward the wolf, staying inside the band);
##   4. after 20 ticks, D for 4 ticks;
##   5. after 20 ticks, D until beyond 72 px, then stay (the wolf runs again and holds again).
## Reads only: the wolf's read-only getter ai_state and the wolf's and the player's positions.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_boss_hysteresis.gd 60      # also 30 and 144
## Prints one line per assertion, "PASS" or "FAIL", the id and what was observed (JSON); then
## "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const GROUND_TOP := 327.0
const SEED := 9
const LENGTH := 360
const STOP := 60.0
const RESTART := 72.0


class Sampler extends Node:
	var ticks := 0
	var rows: Array[Dictionary] = []
	var player: Player
	var wolf: GreatWolf

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		rows.append({"t": ticks, "s": GreatWolf.State.keys()[wolf.ai_state], "wx": wolf.global_position.x,
			"px": player.global_position.x, "d": wolf.global_position.distance_to(player.global_position)})
		ticks += 1


var results: Array[Dictionary] = []
var failures := 0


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


func run() -> void:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = 420.0
	var player: Player = room.get_node("Player")
	player.position = Vector2(560.0, GROUND_TOP)
	root.add_child(room)
	player.invulnerable = 30.0
	var s := Sampler.new()
	s.wolf = wolf
	s.player = player
	root.add_child(s)
	var phase := 0
	var since := 0
	var last_t := -1
	var log_phases := []
	while s.ticks < LENGTH:
		var t := s.ticks
		if t % 2 == 0 and t != last_t and s.rows.size() >= 3:
			last_t = t
			var r: Dictionary = s.rows.back()
			var prev: Dictionary = s.rows[-2]
			match phase:
				0:
					if r.s == "CHASE" and prev.s == "CHASE" and r.wx == prev.wx:
						key(KEY_D, true)
						phase = 1
				1:
					if r.d >= 62.0:
						key(KEY_D, false)
						phase = 2
						since = t
				2:
					if t - since >= 20:
						key(KEY_A, true)
						phase = 3
						since = t
				3:
					if t - since >= 4:
						key(KEY_A, false)
						phase = 4
						since = t
				4:
					if t - since >= 20:
						key(KEY_D, true)
						phase = 5
						since = t
				5:
					if t - since >= 4:
						key(KEY_D, false)
						phase = 6
						since = t
				6:
					if t - since >= 20:
						key(KEY_D, true)
						phase = 7
				7:
					if r.d > RESTART:
						key(KEY_D, false)
						phase = 8
			if log_phases.is_empty() or log_phases.back()[0] != phase:
				log_phases.append([phase, t, snappedf(r.d, 0.01)])
		await process_frame
	key(KEY_A, false)
	key(KEY_D, false)
	var rows := s.rows.slice(0, LENGTH)

	# The first hold: the first CHASE tick whose x equals the tick before's.
	var hold := -1
	for i in range(1, rows.size()):
		if rows[i].s == "CHASE" and rows[i - 1].s == "CHASE" and rows[i].wx == rows[i - 1].wx:
			hold = i
			break
	# The first tick the player is beyond RESTART after the hold.
	var beyond := -1
	for i in range(maxi(hold, 0), rows.size()):
		if hold >= 0 and rows[i].d > RESTART:
			beyond = i
			break
	check("all-phases-ran", phase == 8, {"phases": log_phases})
	check("the-chase-stops-within-60-px", hold > 0 and rows[hold - 1].d <= STOP and rows[hold - 2].d > STOP,
		{"hold_tick": hold, "distance_then": snappedf(rows[hold - 1].d, 0.01) if hold > 0 else -1.0})

	# The band window: from the hold to the tick before the player first goes beyond 72 px.
	var band := rows.slice(hold, beyond) if hold > 0 and beyond > hold else []
	var in_band := band.filter(func(r: Dictionary) -> bool: return r.d > STOP and r.d <= RESTART)
	var lo := 1e9
	var hi := -1e9
	var away := 0
	var toward := 0
	for i in range(1, band.size()):
		if band[i].d > STOP and band[i].d <= RESTART:
			lo = minf(lo, band[i].d)
			hi = maxf(hi, band[i].d)
			if band[i].px > band[i - 1].px:
				away += 1
			elif band[i].px < band[i - 1].px:
				toward += 1
	check("the-player-moved-both-ways-inside-the-band", in_band.size() >= 60 and away > 0 and toward > 0,
		{"ticks_in_band": in_band.size(), "lowest": snappedf(lo, 0.01), "highest": snappedf(hi, 0.01),
		"ticks_moving_away": away, "ticks_moving_toward": toward})
	var moved := []
	for i in range(1, band.size()):
		if band[i].wx != band[i - 1].wx:
			moved.append(band[i].t)
	check("no-toggle-the-wolf-holds-still-in-the-band", not band.is_empty() and moved.is_empty()
		and band.all(func(r: Dictionary) -> bool: return r.s == "CHASE"),
		{"band_ticks": band.size(), "ticks_the_wolf_moved": moved.slice(0, 10)})

	# Beyond 72 px: it runs again (the tree senses on the next tick what this tick's row shows), then holds again.
	var restart := -1
	for i in range(maxi(beyond, 0), rows.size()):
		if beyond >= 0 and rows[i].wx != rows[i - 1].wx:
			restart = i
			break
	check("beyond-72-px-the-chase-starts-again", beyond > 0 and restart > beyond and restart <= beyond + 2
		and rows[restart].s == "CHASE", {"beyond_tick": beyond, "distance": snappedf(rows[beyond].d, 0.01) if beyond > 0
		else -1.0, "restart_tick": restart})
	var hold2 := -1
	for i in range(maxi(restart, 1) + 1, rows.size()):
		if restart > 0 and rows[i].s == "CHASE" and rows[i].wx == rows[i - 1].wx:
			hold2 = i
			break
	check("then-it-holds-again-within-60-px", hold2 > 0 and rows[hold2 - 1].d <= STOP,
		{"hold_tick": hold2, "distance": snappedf(rows[hold2 - 1].d, 0.01) if hold2 > 0 else -1.0})
	var states := {}
	for r: Dictionary in rows.slice(maxi(hold, 0)):
		states[r.s] = true
	check("only-chase-from-the-first-hold-on", hold > 0 and states.keys() == ["CHASE"], {"states": states.keys()})

	room.queue_free()
	s.queue_free()
	await process_frame
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
