extends SceneTree
## A10 (CHANGE-BRIEF revision 6, the dash and the two cooldown bars), run at 30, 60 and 144. Input only (keys and the
## mouse through Input.parse_input_event); test_mode; seed 9. Scenarios:
##   stand_right  boss room, player x 100 (left of the rock, out of the wolf's sight), wolf 560. Shift once at tick 10 (at 30 fps, the first frame from tick 10 on):
##                she faces right, so she dashes right: 6 ticks of exactly 10 px (0.10 s, 60 px), then she stops.
##   move_left    the same room; A held from tick 5, Shift at tick 30: the dash goes left (the way she moves), 60 px in
##                6 ticks, then she runs on at the run speed.
##   rapid_dash   the same room; Shift flips on every frame a new tick ran, from tick 4 to 330: dashes start 120 ticks
##                (2.0 s) apart, rounded up to the next press; the dash bar shows ready exactly when a press dashes,
##                and fills between dashes.
##   rapid_cast   the boss room (player 60, wolf 500) and level 1 as it starts: the left button flips the same way
##                for 200 ticks; the
##                fireball bar shows ready exactly when a click casts, and fills between casts.
##   lunge_*      boss room open floor, player 360, wolf 560: the wolf winds up and lunges at her.
##                lunge_none: she does nothing: the lunge costs 2 HP.
##                lunge_dash: Shift on the first tick she sees the wolf in LUNGE (she faces it): she dashes into and
##                  through it and loses no HP.
##                lunge_early: Shift on the first TELEGRAPH tick instead: the dash is over before the lunge reaches
##                  her, and it costs 2 HP (invulnerable only while the dash lasts).
##   paused       boss room as stand_right: Esc opens the pause menu, Shift is pressed in it, Esc resumes: no dash, then
##                or after.
##   story        a game from the title (no save path): on the title menu Shift changes nothing; in the boss room the
##                tips card and the before scene each take a Shift as "any key": no dash, then or after.
## Reads: the player's and the wolf's positions, the player's HP, the great wolf's read-only ai_state, the two bars'
## `shows_ready` and `fill` (what they draw; ui/cast_ready_cue.gd), the player's `cast_fired` signal (the public event
## the cast sound listens to) to know on which tick a cast happened, as tests/test_boss_cooldown.gd does; in the story
## scenario the story scene's visible lines, the focus owner and the current scene.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_dash.gd 60      # also 30 and 144
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const GROUND_TOP := 327.0
const SEED := 9
const DASH_TICKS := 6
const DASH_STEP := 10.0          # px per tick: 600 px/s at 60 ticks/s
const DASH_COOLDOWN := 120
const BOSS_CAST := 42
const LEVEL_CAST := 21
const Door := preload("res://tests/front_door.gd")


class Sampler extends Node:
	var ticks := 0
	var x: Array[float] = []
	var y: Array[float] = []
	var hp: Array[int] = []
	var wolf_x: Array[float] = []
	var wolf_state: Array[int] = []
	var dash_ready: Array[bool] = []
	var dash_fill: Array[float] = []
	var cast_ready: Array[bool] = []
	var cast_fill: Array[float] = []
	var player: Player
	var wolf: Node2D
	var dash_cue: CastReadyCue
	var cast_cue: CastReadyCue

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		x.append(player.global_position.x)
		y.append(player.global_position.y)
		hp.append(player.hp)
		wolf_x.append(wolf.global_position.x if wolf else 0.0)
		wolf_state.append(int((wolf as GreatWolf).ai_state) if wolf is GreatWolf else -1)
		dash_ready.append(dash_cue.shows_ready if dash_cue else false)
		dash_fill.append(dash_cue.fill if dash_cue else -1.0)
		cast_ready.append(cast_cue.shows_ready if cast_cue else false)
		cast_fill.append(cast_cue.fill if cast_cue else -1.0)
		ticks += 1


var results: Array[Dictionary] = []
var failures := 0
var _s: Sampler
var _room: Node
var _casts: Array[int] = []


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


func start(scene: String, player_x: float, wolf_x: float) -> Player:
	_room = load(scene).instantiate()
	_room.test_mode = true
	var wolf: Node2D = _room.get_node_or_null("Level/GreatWolf")
	if wolf:
		wolf.rng_seed = SEED
		wolf.position.x = wolf_x
	var player: Player = _room.get_node("Player")
	if player_x > 0.0:
		player.position = Vector2(player_x, GROUND_TOP)
	root.add_child(_room)
	_s = Sampler.new()
	_s.player = player
	_s.wolf = wolf if wolf else _room.get_node_or_null("Level/Wolf")
	_s.dash_cue = player.get_node_or_null("DashReadyCue")
	_s.cast_cue = player.get_node_or_null("CastReadyCue")
	root.add_child(_s)
	_casts.clear()
	player.cast_fired.connect(_on_cast)
	return player


func stop() -> Dictionary:
	key(KEY_SHIFT, false)
	key(KEY_A, false)
	button(Vector2.ZERO, false)
	var out := {"x": _s.x.duplicate(), "y": _s.y.duplicate(), "hp": _s.hp.duplicate(), "wolf_x": _s.wolf_x.duplicate(),
		"wolf_state": _s.wolf_state.duplicate(), "dash_ready": _s.dash_ready.duplicate(),
		"dash_fill": _s.dash_fill.duplicate(), "cast_ready": _s.cast_ready.duplicate(),
		"cast_fill": _s.cast_fill.duplicate(), "casts": _casts.duplicate()}
	_room.queue_free()
	_s.queue_free()
	await process_frame
	await process_frame
	return out


## Ticks on which a dash started: the first of a run of ticks that each moved her exactly DASH_STEP sideways.
func dash_starts(x: Array) -> Array[int]:
	var out: Array[int] = []
	var run := 0
	for t in range(1, x.size()):
		var dx: float = absf(x[t] - x[t - 1])
		if absf(dx - DASH_STEP) < 0.01:
			if run == 0:
				out.append(t)
			run += 1
		else:
			run = 0
	return out


## The length of the run of dash ticks from `t0`, and the distance covered over it (signed).
func dash_span(x: Array, t0: int) -> Dictionary:
	var n := 0
	while t0 + n < x.size() and absf(absf(x[t0 + n] - x[t0 + n - 1]) - DASH_STEP) < 0.01:
		n += 1
	return {"ticks": n, "distance": snappedf(x[t0 + n - 1] - x[t0 - 1], 0.001)}


## Plays ticks until `length`; on each new tick calls `step(t)`. Frames at 30 fps carry two ticks.
func ticks_until(length: int, step: Callable) -> void:
	var last_t := -1
	while _s.ticks < length:
		var t := _s.ticks
		if t != last_t:
			last_t = t
			step.call(t)
		await process_frame


func gaps(ts: Array) -> Array:
	var g := []
	for i in range(1, ts.size()):
		g.append(ts[i] - ts[i - 1])
	return g


## For every press: it acted on its tick exactly when the bar showed ready at the end of the tick before.
func mismatches(presses: Array, acted: Array, ready: Array) -> Array:
	var bad := []
	for p: int in presses:
		if p < 1 or p >= ready.size():
			continue
		var did: bool = acted.has(p)
		var shown: bool = ready[p - 1]
		if did != shown:
			bad.append({"press_tick": p, "acted": did, "ready_before": shown})
	return bad


## Between consecutive actions, the bar's fill never drops and runs from below 0.05 to 1.
func fills_between(acts: Array, fill: Array) -> bool:
	if acts.size() < 2:
		return false
	for i in range(1, acts.size()):
		var seg: Array = fill.slice(acts[i - 1], acts[i])
		if seg.is_empty() or float(seg[0]) > 0.05 or float(seg[-1]) < 1.0:
			return false
		for j in range(1, seg.size()):
			if float(seg[j]) < float(seg[j - 1]) - 0.0001:
				return false
	return true


func rapid(scene: String, player_x: float, wolf_x: float, length: int, what: String) -> Dictionary:
	var player := start(scene, player_x, wolf_x)
	var presses: Array[int] = []
	var down := [false]
	await ticks_until(length, func(t: int) -> void:
		if t < 4:   # from tick 4, so the sampler has her position before the first dash
			return
		down[0] = not down[0]
		if what == "dash":
			key(KEY_SHIFT, down[0])
		else:
			button(Vector2(600, 300), down[0])
		if down[0]:
			presses.append(t))   # flushed at the next frame's start: the first tick of that frame sees it
	var out := await stop()
	out["presses"] = presses
	out["press_every"] = presses[1] - presses[0] if presses.size() > 1 else 0
	return out


func lunge(mode: String) -> Dictionary:
	var player := start("res://game/boss_room.tscn", 360.0, 560.0)
	var wolf: GreatWolf = _room.get_node("Level/GreatWolf")
	var pressed_at := [-1]
	var lunge_end := [-1]
	await ticks_until(400, func(t: int) -> void:
		var st := wolf.ai_state
		var trigger := GreatWolf.State.LUNGE if mode == "dash" else GreatWolf.State.TELEGRAPH
		if mode != "none" and pressed_at[0] < 0 and st == trigger:
			key(KEY_SHIFT, true)
			pressed_at[0] = t
		elif pressed_at[0] >= 0 and t == pressed_at[0] + 2:
			key(KEY_SHIFT, false)
		if lunge_end[0] < 0 and st == GreatWolf.State.RECOVER:
			lunge_end[0] = t
		if lunge_end[0] >= 0 and t > lunge_end[0] + 5:
			_s.ticks = 400)   # one lunge is enough
	var out := await stop()
	out["pressed_at"] = pressed_at[0]
	return out


func run() -> void:
	# Distance and direction.
	start("res://game/boss_room.tscn", 100.0, 560.0)
	var sent := [0]   # how many of the scheduled key events were sent (at 30 fps a frame carries two ticks)
	await ticks_until(40, func(t: int) -> void:
		if sent[0] == 0 and t >= 10:
			key(KEY_SHIFT, true)
			sent[0] = 1
		elif sent[0] == 1 and t >= 12:
			key(KEY_SHIFT, false)
			sent[0] = 2)
	var right := await stop()
	var r_starts := dash_starts(right.x)
	var r_span := dash_span(right.x, r_starts[0]) if r_starts.size() == 1 else {}
	var r_after: Array = right.x.slice(r_starts[0] + DASH_TICKS, right.x.size()) if r_starts.size() == 1 else []
	var r_still := r_after.all(func(v: float) -> bool: return absf(v - float(r_after[0])) < 0.01) if not r_after.is_empty() else false
	var r_level := (right.y as Array).all(func(v: float) -> bool: return absf(v - float(right.y[0])) < 0.01)
	check("standing-facing-right-dashes-60-px-right-in-6-ticks-then-stops", r_starts.size() == 1
		and r_span.ticks == DASH_TICKS and absf(r_span.distance - 60.0) < 0.01 and r_still and r_level,
		{"dash_starts": r_starts, "span": r_span, "still_after": r_still, "level": r_level})

	start("res://game/boss_room.tscn", 300.0, 560.0)
	sent[0] = 0
	await ticks_until(60, func(t: int) -> void:
		if sent[0] == 0 and t >= 5:
			key(KEY_A, true)
			sent[0] = 1
		elif sent[0] == 1 and t >= 30:
			key(KEY_SHIFT, true)
			sent[0] = 2
		elif sent[0] == 2 and t >= 32:
			key(KEY_SHIFT, false)
			sent[0] = 3)
	var left := await stop()
	var l_starts := dash_starts(left.x)
	var l_span := dash_span(left.x, l_starts[0]) if l_starts.size() == 1 else {}
	var l_after: float = left.x[-1] - left.x[-2]
	check("moving-left-dashes-60-px-left-then-runs-on", l_starts.size() == 1 and l_span.ticks == DASH_TICKS
		and absf(l_span.distance + 60.0) < 0.01 and absf(l_after + Tuning.RUN_SPEED / 60.0) < 0.01,
		{"dash_starts": l_starts, "span": l_span, "step_at_the_end": l_after})

	# Cooldown and the dash bar.
	var rd := await rapid("res://game/boss_room.tscn", 100.0, 560.0, 330, "dash")
	var d_starts := dash_starts(rd.x)
	var d_gaps := gaps(d_starts)
	var every: int = rd.press_every
	check("dashes-start-2.0-s-apart", d_starts.size() == 3 and d_gaps.all(func(g: int) -> bool:
		return g >= DASH_COOLDOWN and g < DASH_COOLDOWN + every), {"dash_starts": d_starts, "gaps": d_gaps,
		"press_every": every})
	var d_bad := mismatches(rd.presses, d_starts, rd.dash_ready)
	check("dash-bar-is-ready-exactly-when-a-press-dashes", not rd.presses.is_empty() and d_bad.is_empty()
		and (rd.dash_fill as Array).min() >= 0.0, {"mismatches": d_bad.slice(0, 8), "presses": rd.presses.size()})
	check("dash-bar-fills-between-dashes", fills_between(d_starts, rd.dash_fill),
		{"fill_after_each_dash": d_starts.map(func(t: int) -> Array: return [rd.dash_fill[t], rd.dash_fill[mini(t + 60, rd.dash_fill.size() - 1)]])})

	# The fireball bar, both rooms.
	for room_case: Array in [["boss-room", "res://game/boss_room.tscn", 60.0, 500.0, BOSS_CAST],
			["level-1", "res://game/main.tscn", 0.0, 0.0, LEVEL_CAST]]:
		var rc := await rapid(room_case[1], room_case[2], room_case[3], 200, "cast")
		var bad := mismatches(rc.presses, rc.casts, rc.cast_ready)
		check("%s-fireball-bar-is-ready-exactly-when-a-click-casts" % room_case[0], rc.casts.size() >= 3
			and bad.is_empty() and (rc.cast_fill as Array).min() >= 0.0, {"casts": rc.casts, "mismatches": bad.slice(0, 8)})
		check("%s-fireball-bar-fills-between-casts" % room_case[0], fills_between(rc.casts, rc.cast_fill),
			{"casts": rc.casts, "fill_after_each_cast": (rc.casts as Array).map(func(t: int) -> float: return rc.cast_fill[t])})

	# Invulnerable while the dash lasts.
	var none := await lunge("none")
	var through := await lunge("dash")
	var early := await lunge("early")
	var lost := func(o: Dictionary) -> int: return int(o.hp[0]) - int(o.hp[-1])
	check("a-lunge-costs-2-hp-without-a-dash", lost.call(none) == 2, {"hp": [none.hp[0], none.hp[-1]]})
	var t_starts := dash_starts(through.x)
	var crossed := false
	if not t_starts.is_empty():
		var t0: int = t_starts[0]
		var t1: int = mini(t0 + DASH_TICKS + 30, through.x.size() - 1)
		crossed = signf(through.wolf_x[t0 - 1] - through.x[t0 - 1]) != signf(through.wolf_x[t1] - through.x[t1])
	check("a-dash-into-the-lunge-costs-no-hp-and-passes-through-the-wolf", t_starts.size() == 1 and lost.call(through) == 0
		and crossed, {"pressed_tick": through.pressed_at, "dash_starts": t_starts, "hp": [through.hp[0], through.hp[-1]],
		"crossed": crossed})
	check("a-dash-that-ends-before-the-lunge-arrives-costs-2-hp", dash_starts(early.x).size() == 1
		and lost.call(early) == 2, {"pressed_tick": early.pressed_at, "dash_starts": dash_starts(early.x),
		"hp": [early.hp[0], early.hp[-1]]})

	# No dash while paused (the pause menu is open).
	var p := start("res://game/boss_room.tscn", 100.0, 560.0)
	var x0 := p.global_position.x
	await ticks_until(10, func(_t: int) -> void: pass)
	key(KEY_ESCAPE, true)
	await process_frame
	await process_frame
	key(KEY_ESCAPE, false)
	await process_frame
	var was_paused := paused
	key(KEY_SHIFT, true)
	for i in 6:
		await process_frame
	key(KEY_SHIFT, false)
	for i in 30:
		await process_frame
	var x_paused := p.global_position.x
	key(KEY_ESCAPE, true)
	await process_frame
	await process_frame
	key(KEY_ESCAPE, false)
	var resumed_at := _s.ticks
	await ticks_until(resumed_at + 30, func(_t: int) -> void: pass)
	var pz := await stop()
	check("no-dash-in-the-pause-menu-or-after-resuming", was_paused and dash_starts(pz.x).is_empty()
		and absf(x_paused - x0) < 0.01 and absf(float(pz.x[-1]) - x0) < 0.01,
		{"paused": was_paused, "x_start": x0, "x_in_menu": x_paused, "x_30_ticks_after_resume": pz.x[-1],
		"dash_starts": dash_starts(pz.x)})

	# No dash on the title menu or in a story scene.
	var d := Door.new(self)
	Session.end()
	BestTime.path = ""
	var t: Node = load(Door.TITLE).instantiate()
	t.save_path = ""
	t.test_mode = true
	root.add_child(t)
	current_scene = t
	await d.frames(3)
	await d.tap(KEY_SHIFT)
	await d.frames(4)
	var title_ok := d.scene_path() == Door.TITLE and d.focus_name() == "Start" and d.story() == null
	await d.tap(KEY_ENTER)
	await d.wait_story(true, 10)
	await d.tap(KEY_ESCAPE)
	await d.wait_scene(Door.LEVEL_1)
	change_scene_to_file(Door.BOSS_ROOM)
	await d.wait_scene(Door.BOSS_ROOM, 30)
	await d.wait_story(true, 10)
	var pl: Node2D = current_scene.get_node("Player")
	var sx := pl.global_position.x
	var lines := []
	for i in 3:   # the tips card, then the before scene's two lines
		lines.append(d.story_line())
		await d.tap(KEY_SHIFT)
		await d.wait_story(true, 10)
	await d.wait_story(false, 10)
	var closed := d.story_line().is_empty()
	await d.frames(20)
	var ex := pl.global_position.x
	check("no-dash-on-the-title-menu-or-in-a-story-scene", title_ok and closed and lines.size() == 3
		and lines.all(func(l: Array) -> bool: return l.size() == 2) and absf(ex - sx) < 0.01,
		{"title_unchanged": title_ok, "lines_closed_by_shift": lines.map(func(l: Array) -> String: return l[0] if l.size() == 2 else ""),
		"closed": closed, "x_open": sx, "x_20_frames_after": ex})
	Session.end()
	d.free_samplers()

	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures > 0 else 0)
