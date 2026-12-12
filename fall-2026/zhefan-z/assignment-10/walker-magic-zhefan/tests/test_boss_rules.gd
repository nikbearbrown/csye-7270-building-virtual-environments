extends SceneTree
## Assignment 9, B3: the great wolf's observable rules R1-R7 (CHANGE-BRIEF.md "Implementation specification"), and R6
## revised and R8 (the brief's revision 2026-12-08, after the playtest: the wolf chases), through the real game loop of res://game/boss_room.tscn at a pinned rate (run at 30, 60 and 144).
## The player moves only by key events (D) and casts only by mouse events (motion to the aim point, left click), all
## through Input.parse_input_event, on even ticks so the schedule holds at 30 fps (two ticks per frame). Nothing here
## ticks the tree or calls a condition, action, command(), take_damage() or any other decision or transition function.
## The only writes are fixtures before the first tick: the player's and the wolf's start x, the wolf's rng_seed, and
## in two R7 scenarios the wolf's start HP (1), so a single hit can land in a chosen state, and in two R8 scenarios the
## wolf's left bound (min_x 430, so it cannot reach the player behind the rock and R1 never takes over).
## A Sampler (process_physics_priority 1000, after the wolf, the player and the fireballs) records each tick: the
## wolf's state, HP, x and facing, the player's x and HP, the blackboard's "was_hit" fact (read only), the armour
## flag, the clip playing and the green of the warning line's and the eye glow's modulate (gold ~0.8, red ~0.35;
## R3 revised, 2026-12-08 evening), and an oracle of its own: the distance between the two and a
## ray from the wolf's eye to the player's centre against the world and the rock. The wolf senses at tick t + 1 what
## the oracle records at the end of tick t.
## A hit tick is a tick whose row shows the wolf's HP lower than the row before; "during X" means the row before
## the hit tick shows X (a hit is resolved before the wolf's update in that tick).
## A10 run 5 (CHANGE-BRIEF revision 5, approved rewrite): the rock stops fireballs, including a shot whose path from
## her body to the staff tip crosses it. Every scenario that hit the wolf from behind the rock or across it is rewritten
## so the same rule is still reached by input only (old and new values in each scenario's comment and in HANDOFF):
##   - the R8 hits without line of sight (hit_behind_rock, provoked_expires, hit_while_chasing): a jump-shot over the
##     rock from x 255 (W held 30 ticks from tick 10, the cast aimed 50 px above the wolf's feet at the apex); the wolf
##     starts at 560 (was 500) and, in the two held scenarios, min_x is 520 (was 430: a jump-shot cannot clear the rock
##     and come down onto a wolf at 430);
##   - hit_in_pause: she holds D from tick 2 to 64 from x 220, jumps at tick 10 and casts over the rock at the apex; she
##     walks out into sight beyond 160 px and the fireball lands during the pause (was: from x 265, the cast at tick 0);
##   - far_shooter: from x 60 every fireball now bursts on the rock, so the check asserts that (was: the wolf falls);
##   - ten_hits: the peek recipe (tests/save_fight.gd), player 345: out at x 345, behind the rock at x 290 during the
##     wolf's armoured TELEGRAPH and its LUNGE (was: player 265 behind the rock, standing still).
## The peek recipe reads the wolf's read-only ai_state and ai_armoured and the player's x to decide which key to hold.
## From fall-2026/zhefan-z/assignment-9/:
##   ./scripts/run-test.sh test_boss_rules.gd 60      # also 30 and 144
## Prints one line per assertion, "PASS" or "FAIL", the rule, the id and what was observed (JSON); then
## "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const GROUND_TOP := 327.0
const SEED := 9
const SIGHT_MASK := (1 << 0) | (1 << 5)
## A10, CHANGE-BRIEF revision 3: the rock stops the great wolf's body. Its right side is x 328; the wolf's body reaches
## 64 px left of its feet (96 px wide, offset -16), so a wolf stopped against it from the right stands at x 392.
const ROCK_RIGHT := 328.0
const ROCK_STOP_EDGE := 64.0
## hit_in_pause: D held from tick 2 to PAUSE_WALK_END (out from behind the rock, into sight beyond 160 px), the cast
## aimed at PAUSE_CAST.
## Run 5: was 44 and 0 (from x 265; the cast at tick 0 now bursts on the rock). Now from x 220: D held from tick 2 to 64,
## the jump-shot from tick 10 (tests above).
const PAUSE_WALK_END := 64
const PAUSE_CAST := 0
## Run 5: the peek recipe, shared with the save tests.
const Fight := preload("res://tests/save_fight.gd")


class Sampler extends Node:
	var ticks := 0
	var rows: Array[Dictionary] = []
	var player: Player
	var wolf: GreatWolf
	var defeats := 0

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		var eye := wolf.global_position + Vector2(GreatWolf.EYE.x * wolf.facing, GreatWolf.EYE.y)
		var centre := player.global_position + Vector2(0, -22)
		var q := PhysicsRayQueryParameters2D.create(eye, centre, SIGHT_MASK, [wolf.get_rid()])
		var blocked := not wolf.get_world_2d().direct_space_state.intersect_ray(q).is_empty()
		rows.append({"t": ticks, "s": GreatWolf.State.keys()[wolf.state], "hp": wolf.hp,
			"x": snappedf(wolf.global_position.x, 0.01), "f": wolf.facing, "px": snappedf(player.global_position.x, 0.01),
			"php": player.hp, "dist": snappedf(wolf.global_position.distance_to(player.global_position), 0.01),
			"vis": not blocked and not player.is_failing, "wh": bool(wolf.bb.facts.get(&"was_hit", false)),
			"arm": wolf.armoured, "clip": str(wolf.anim.current_animation),
			"line_g": snappedf((wolf.get_node("Facing/WarningLine") as CanvasItem).modulate.g, 0.01),
			"eye_g": snappedf((wolf.get_node("Facing/Body/Eyes") as CanvasItem).modulate.g, 0.01)})
		ticks += 1


var results: Array[Dictionary] = []
var failures := 0
var room: Node
var wolf: GreatWolf


func _initialize() -> void:
	call_deferred("run")


func check(rule: String, id: String, passed: bool, observed: Dictionary) -> void:
	results.append({"rule": rule, "id": id, "status": "PASS" if passed else "FAIL"})
	if not passed:
		failures += 1
	print("%s %s %s %s" % ["PASS" if passed else "FAIL", rule, id, JSON.stringify(observed)])


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


var _mouse := Vector2.ZERO


## The boss room's camera sits at the room's centre, so screen coordinates equal world coordinates.
func send(e: Array) -> void:
	match e[0]:
		"key":
			key(e[2], e[3])
		"aim_wolf":
			# The wolf's body centre now, plus `lead` px the way it faces (it may move while the fireball flies).
			_mouse = wolf.global_position + Vector2(wolf.facing * float(e[2]), float(e[3]) if e.size() > 3 else -28.0)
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


## A cast: aim at tick t, press at t + 2, release at t + 4. `dy` (run 5): the aim's height above the wolf's feet.
func cast_at(t: int, lead := 0.0, dy := -28.0) -> Array:
	return [["aim_wolf", t, lead, dy], ["click", t + 2, true], ["click", t + 4, false]]


## Run 5: a jump-shot over the rock: W held from tick `w` for 30 ticks, the cast aimed 50 px above the wolf's feet at
## tick `w` + 18 (pressed at the apex).
func jump_shot(w: int) -> Array:
	return [["key", w, KEY_W, true], ["key", w + 30, KEY_W, false]] + cast_at(w + 18, 0.0, -50.0)


func play(sc: Dictionary) -> Dictionary:
	room = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	wolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = sc.get("seed", SEED)
	wolf.position.x = sc.wolf_x
	if sc.has("wolf_hp"):
		wolf.hp = sc.wolf_hp
	if sc.has("wolf_min_x"):
		wolf.min_x = sc.wolf_min_x
	var player: Player = room.get_node("Player")
	player.position = Vector2(sc.player_x, GROUND_TOP)
	root.add_child(room)
	var sampler := Sampler.new()
	sampler.player = player
	sampler.wolf = wolf
	wolf.defeated.connect(func() -> void: sampler.defeats += 1)
	root.add_child(sampler)
	var pending: Array = sc.events.duplicate()
	pending.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	var late := []
	var peeker: RefCounted = Fight.Peek.new(self) if sc.get("peek", false) else null
	var peeked := -1
	while sampler.ticks < sc.length:
		if peeker and sampler.ticks != peeked:
			peeked = sampler.ticks
			peeker.step(player, wolf)
		while not pending.is_empty() and pending[0][1] <= sampler.ticks:
			var e: Array = pending.pop_front()
			if e[1] != sampler.ticks:
				late.append({"event": str(e), "sent_before_tick": sampler.ticks})
			send(e)
		await process_frame
	var rows := sampler.rows.slice(0, sc.length)
	var out := {"rows": rows, "late": late, "defeats": sampler.defeats, "cleared": room.cleared,
		"boss_down_text": room.hud.message_text()}
	key(KEY_D, false)
	key(KEY_A, false)
	key(KEY_W, false)
	if peeker:
		peeker.release()
	send(["click", 0, false])
	room.queue_free()
	sampler.queue_free()
	await process_frame
	await process_frame
	return out


## [[state, first tick, length], ...]
func runs(rows: Array) -> Array:
	var out := []
	for r: Dictionary in rows:
		if out.is_empty() or out.back()[0] != r.s:
			out.append([r.s, r.t, 0])
		out.back()[2] += 1
	return out


func runs_text(rows: Array) -> String:
	return ", ".join(runs(rows).map(func(x: Array) -> String: return "%s@%d x%d" % x))


func first(rows: Array, from: int, pred: Callable) -> int:
	for i in range(from, rows.size()):
		if pred.call(rows[i]):
			return i
	return -1


func hit_ticks(rows: Array, start_hp: int) -> Array:
	var out := []
	var prev := start_hp
	for r: Dictionary in rows:
		if r.hp < prev:
			out.append(r.t)
		prev = r.hp
	return out


## R3 revised: a row of an ordinary telegraph (not armoured, the red clip) and of an armoured one (the gold clip).
func red_telegraph(r: Dictionary) -> bool:
	return not r.arm and r.clip == "telegraph" and r.line_g < 0.4


func gold_telegraph(r: Dictionary) -> bool:
	return r.arm and r.clip == str(GreatWolf.ARMOURED_TELEGRAPH_CLIP) and r.line_g > 0.7 and r.eye_g > 0.7 \
		and r.eye_g < 0.9


func run_at(rows: Array, t: int) -> Array:
	for r: Array in runs(rows):
		if t >= r[1] and t < r[1] + r[2]:
			return r
	return []


func scenarios() -> Dictionary:
	# Run 4 (CHANGE-BRIEF revision 4, approved): the boss room's fireball interval is doubled (42 ticks), so a cast
	# every 24 ticks loses every other click. ten_hits and far_shooter now cast every 48 ticks, 20 times, and run
	# longer (ten_hits 360 -> 520 ticks, far_shooter 300 -> 560). Was: 14 and 12 casts every 24 ticks.
	var hits := []
	for i in 20:
		hits.append_array(cast_at(4 + 48 * i))   # run 5: aimed at the wolf (was 30 px ahead, from behind the rock)
	var still := []
	for i in 10:
		still.append_array(cast_at(2 + 24 * i))
	var far := []
	for i in 20:
		far.append_array(cast_at(4 + 48 * i))
	return {
		# R1, R2, R5: walk from behind the rock into the open and into range.
		"walk_in": {"player_x": 200.0, "wolf_x": 500.0, "length": 260, "events": [
			["key", 10, KEY_D, true], ["key", 96, KEY_D, false]]},
		# R3, R5: in range from the start; a fireball lands during the first TELEGRAPH.
		"hit_telegraph": {"player_x": 360.0, "wolf_x": 500.0, "length": 240, "events": cast_at(2)},
		# R4: the same, the fireball landing during the LUNGE.
		"hit_lunge": {"player_x": 360.0, "wolf_x": 500.0, "length": 140, "events": cast_at(36)},
		# R6: visible beyond the lunge range.
		"approach": {"player_x": 330.0, "wolf_x": 500.0, "length": 120, "events": []},
		# R6 and R1's line of sight: within 160 px but behind the rock.
		"behind_rock": {"player_x": 260.0, "wolf_x": 400.0, "length": 240, "events": []},
		# R7: ten fireballs. Run 5: the peek recipe from x 345, 700 ticks (was: from behind the rock, x 265, 520 ticks).
		"ten_hits": {"player_x": 345.0, "wolf_x": 500.0, "length": 700, "events": hits, "peek": true},
		# R7: the killing hit during TELEGRAPH, then during LUNGE (start HP 1).
		"kill_in_telegraph": {"player_x": 360.0, "wolf_x": 500.0, "wolf_hp": 1, "length": 60, "events": cast_at(2)},
		"kill_in_lunge": {"player_x": 360.0, "wolf_x": 500.0, "wolf_hp": 1, "length": 90, "events": cast_at(36)},
		# The seeded idle pause: the approach again, same seed.
		"approach_again": {"player_x": 330.0, "wolf_x": 500.0, "length": 120, "events": []},
		# R6 revised: visible, 220 px away: the pause, then the chase into range.
		"chase_on_sight": {"player_x": 340.0, "wolf_x": 560.0, "length": 120, "events": []},
		# R8: hit while patrolling, from behind the rock: chase at once, without line of sight, until R1.
		# Run 5: a jump-shot over the rock from x 255, wolf 560 (was: player 265, wolf 500, cast_at(4, 30)).
		"hit_behind_rock": {"player_x": 255.0, "wolf_x": 560.0, "length": 200, "events": jump_shot(10)},
		# R8: hit while pausing (the player walks out from behind the rock; the fireball lands during the pause).
		# Run 5: from x 220 she jump-shoots over the rock while walking out (was: from x 265, cast_at(0) on the way).
		"hit_in_pause": {"player_x": 220.0, "wolf_x": 560.0, "length": 160, "events": [
			["key", 2, KEY_D, true], ["key", PAUSE_WALK_END, KEY_D, false]] + jump_shot(10).slice(0, 2)
			+ cast_at(26, 0.0, -50.0)},
		# R8: hit while patrolling, the wolf held to x >= min_x so it cannot reach R1: the chase ends after 180 ticks.
		# Run 5: a jump-shot from x 255, wolf 560, min_x 520 (was: player 265, wolf 500, min_x 430, cast_at(4, 30)).
		"provoked_expires": {"player_x": 255.0, "wolf_x": 560.0, "wolf_min_x": 520.0, "length": 280,
			"events": jump_shot(10)},
		# R8: the same, hit again while chasing: 180 ticks from the second hit.
		# Run 5: two jump-shots, from tick 10 and 100 (was: cast_at(4, 30) + cast_at(100) from x 265).
		"hit_while_chasing": {"player_x": 255.0, "wolf_x": 560.0, "wolf_min_x": 520.0, "length": 360,
			"events": jump_shot(10) + jump_shot(100)},
		# The playtest: standing still at the far side and casting at the cooldown (every 24 ticks) is not safe.
		# (Run 4: every 48 ticks, the boss room's cooldown being 42.)
		"far_shooter": {"player_x": 60.0, "wolf_x": 500.0, "length": 560, "events": far},
		# R3 revised: a still player in range casting on every cooldown (every 24 ticks): a stagger, the armoured (gold)
		# telegraph and its lunge, then a telegraph that can be staggered again.
		"still_in_range": {"player_x": 360.0, "wolf_x": 500.0, "length": 230, "events": still},
	}


func run() -> void:
	Controls.ensure()
	await process_frame
	var out := {}
	var late := {}
	var scs := scenarios()
	for name: String in scs:
		out[name] = await play(scs[name])
		if not out[name].late.is_empty():
			late[name] = out[name].late
		print("# %s: %s" % [name, runs_text(out[name].rows)])
	check("-", "every-event-on-its-tick", late.is_empty(), {"late": late})

	# --- R1: TELEGRAPH within one decision tick of the player entering range in sight ---
	var w: Array = out.walk_in.rows
	var seen := first(w, 0, func(r: Dictionary) -> bool: return r.vis and r.dist <= 160.0)
	var tel := first(w, 0, func(r: Dictionary) -> bool: return r.s == "TELEGRAPH")
	check("R1", "walk-in-telegraph-within-one-tick", seen >= 0 and tel >= seen and tel - seen <= 1,
		{"oracle_in_range_and_visible_tick": seen, "telegraph_tick": tel, "row": w[seen] if seen >= 0 else {}})
	var h: Array = out.hit_telegraph.rows
	check("R1", "in-range-at-start-telegraph-on-first-tick", h[0].s == "TELEGRAPH" and h[0].vis,
		{"row0": h[0]})

	# --- R2: TELEGRAPH 45 ticks, LUNGE on the next tick for 24 ---
	var tr := run_at(w, tel) if tel >= 0 else []
	var lr := run_at(w, tel + 45) if tel >= 0 else []
	check("R2", "telegraph-lasts-45-ticks", not tr.is_empty() and tr[0] == "TELEGRAPH" and tr[2] == 45, {"run": tr})
	check("R2", "lunge-starts-the-next-tick-and-lasts-24", not lr.is_empty() and lr[0] == "LUNGE" and lr[1] == tel + 45
		and lr[2] == 24, {"run": lr})
	var lunge_dx: float = w[tel + 45 + 23].x - w[tel + 44].x if lr.size() == 3 else 0.0
	var lunge_hurt: bool = w[tel + 45 + 23].php == w[tel + 44].php - 2 if lr.size() == 3 else false
	# A10, CHANGE-BRIEF revision 3 (approved): the rock stops the great wolf's body, its lunge included. In walk_in the
	# wolf lunges left from the right of the rock, so the lunge ends with the body's left edge (x - 64) at the rock's
	# right side (x 328). Was: dx < -150 and the player loses 2 HP; now -45.75 px, stopped by the rock, still 2 HP.
	var lunge_edge: float = w[tel + 45 + 23].x - ROCK_STOP_EDGE if lr.size() == 3 else 0.0
	check("-", "the-lunge-is-stopped-by-the-rock-and-costs-the-player-2-hp", lunge_dx < 0.0
		and absf(lunge_edge - ROCK_RIGHT) <= 1.0 and lunge_hurt, {"dx": lunge_dx, "body_left_edge_end": lunge_edge,
		"player_hp_before_after": [w[tel + 44].php, w[mini(tel + 68, w.size() - 1)].php]})

	# --- R5: RECOVER 40 after LUNGE, no TELEGRAPH until it ends ---
	var rr := run_at(w, tel + 69) if tel >= 0 else []
	var tel_in_recover := false
	if rr.size() == 3:
		for t in range(rr[1], rr[1] + rr[2]):
			tel_in_recover = tel_in_recover or w[t].s == "TELEGRAPH"
	check("R5", "recover-lasts-40-ticks-after-lunge", rr.size() == 3 and rr[0] == "RECOVER" and rr[1] == tel + 69
		and rr[2] == 40 and not tel_in_recover, {"run": rr})

	# --- R3: a hit during TELEGRAPH -> STAGGER on the hit tick; that cycle's LUNGE never starts ---
	var hh := hit_ticks(h, GreatWolf.MAX_HP)
	var ht: int = hh[0] if not hh.is_empty() else -1
	var during: String = h[ht - 1].s if ht > 0 else ""
	check("R3", "hit-during-telegraph-staggers-on-the-hit-tick", ht > 0 and during == "TELEGRAPH"
		and h[ht].s == "STAGGER", {"hit_tick": ht, "before": during, "on_hit_tick": h[ht].s if ht >= 0 else ""})
	var next_tel := first(h, ht + 1, func(r: Dictionary) -> bool: return r.s == "TELEGRAPH")
	var lunge_between := first(h, 0, func(r: Dictionary) -> bool: return r.s == "LUNGE")
	check("R3", "that-cycles-lunge-never-starts", ht > 0 and (lunge_between == -1 or lunge_between > next_tel)
		and next_tel > ht, {"first_lunge": lunge_between, "next_telegraph": next_tel})

	# --- R5: STAGGER 40; the next TELEGRAPH is a fresh one (the lunge branch was reset) ---
	var sr := run_at(h, ht) if ht > 0 else []
	check("R5", "stagger-lasts-40-ticks", sr.size() == 3 and sr[0] == "STAGGER" and sr[1] == ht and sr[2] == 40,
		{"run": sr})
	var ntr := run_at(h, next_tel) if next_tel > 0 else []
	var after_next: String = h[next_tel + 45].s if next_tel > 0 and next_tel + 45 < h.size() else ""
	check("R3", "after-stagger-a-full-45-tick-telegraph-then-lunge", ntr.size() == 3 and ntr[2] == 45
		and after_next == "LUNGE", {"run": ntr, "tick_after": after_next})

	# --- R4: a hit during LUNGE costs HP and does not cancel it ---
	var l: Array = out.hit_lunge.rows
	var lh := hit_ticks(l, GreatWolf.MAX_HP)
	var lt: int = lh[0] if not lh.is_empty() else -1
	var lrun := run_at(l, lt - 1) if lt > 0 else []
	check("R4", "hit-during-lunge-costs-1-hp", lt > 0 and l[lt - 1].s == "LUNGE" and l[lt].hp == GreatWolf.MAX_HP - 1,
		{"hit_tick": lt, "before": l[lt - 1].s if lt > 0 else "", "hp": l[lt].hp if lt >= 0 else -1})
	var after_lunge: String = l[lrun[1] + 24].s if lrun.size() == 3 and lrun[1] + 24 < l.size() else ""
	check("R4", "the-lunge-runs-its-24-ticks-then-recover", lrun.size() == 3 and lrun[0] == "LUNGE" and lrun[2] == 24
		and after_lunge == "RECOVER", {"run": lrun, "tick_after": after_lunge})

	# --- R6: visible beyond range -> approach (since the revision, the chase: state CHASE); not visible -> patrol ---
	var a: Array = out.approach.rows
	var far_rows := a.filter(func(r: Dictionary) -> bool: return r.vis and r.dist > 160.0)
	var far_states := {}
	for r: Dictionary in far_rows:
		far_states[r.s] = true
	var approach_rows := a.filter(func(r: Dictionary) -> bool: return r.s == "CHASE")
	var closing: bool = approach_rows.size() > 1 and approach_rows.back().x < approach_rows[0].x
	check("R6", "visible-beyond-range-approaches", not far_rows.is_empty() and not far_states.has("PATROL")
		and far_states.keys().all(func(s: String) -> bool: return s in ["IDLE", "CHASE"]) and closing,
		{"states_while_far": far_states.keys(), "approach_ticks": approach_rows.size(),
			"x_first_last_approach": [approach_rows[0].x if closing else 0.0, approach_rows.back().x if closing else 0.0]})
	var b: Array = out.behind_rock.rows
	var b_states := {}
	var b_vis := false
	var b_min_dist := INF
	for r: Dictionary in b:
		b_states[r.s] = true
		b_vis = b_vis or r.vis
		b_min_dist = minf(b_min_dist, r.dist)
	check("R6", "behind-the-rock-patrols", not b_vis and b_states.keys() == ["PATROL"],
		{"states": b_states.keys(), "ever_visible": b_vis})
	check("R1", "within-160-behind-the-rock-no-telegraph", b_min_dist <= 160.0 and not b_states.has("TELEGRAPH"),
		{"closest_px": b_min_dist})

	# --- R6 revised: visible beyond 160 px -> a seeded pause, then the chase at a fast run until R1 ---
	var c: Array = out.chase_on_sight.rows
	var ctel := first(c, 0, func(r: Dictionary) -> bool: return r.s == "TELEGRAPH")
	var cseen := first(c, 0, func(r: Dictionary) -> bool: return r.vis and r.dist <= 160.0)
	var before_tel: Array = runs(c.slice(0, ctel)) if ctel > 0 else []
	var far_vis: bool = cseen > 0 and c.slice(0, cseen).all(func(r: Dictionary) -> bool: return r.vis and r.dist > 160.0)
	check("R6", "visible-beyond-range-pause-then-chase-then-telegraph", far_vis and before_tel.size() == 2
		and before_tel[0][0] == "IDLE" and before_tel[0][2] >= GreatWolf.PAUSE_MIN_TICKS
		and before_tel[0][2] <= GreatWolf.PAUSE_MAX_TICKS and before_tel[1][0] == "CHASE"
		and ctel >= cseen and ctel - cseen <= 1, {"runs_before_telegraph": before_tel, "oracle_in_range_tick": cseen,
			"telegraph_tick": ctel})
	var steps := []
	for i in range(1, c.size()):
		if c[i].s == "CHASE" and c[i - 1].s == "CHASE":
			steps.append(c[i].x - c[i - 1].x)
	var per_tick := GreatWolf.CHASE_SPEED / 60.0
	var steady := steps.size() >= 10 and steps.all(func(d: float) -> bool: return absf(d + per_tick) < 0.05)
	var total := 0.0
	for d: float in steps:
		total += d
	var measured: float = -60.0 * total / maxi(steps.size(), 1)
	check("R6", "the-chase-is-a-fast-run-faster-than-the-player", steady and measured >= 1.5 * Tuning.RUN_SPEED,
		{"chase_ticks": steps.size(), "measured_px_per_s": snappedf(measured, 0.1),
			"player_run_px_per_s": Tuning.RUN_SPEED})

	# --- R8: a hit while patrolling -> CHASE on the hit tick, toward the player, without line of sight, until R1 ---
	var r8: Array = out.hit_behind_rock.rows
	var r8h := hit_ticks(r8, GreatWolf.MAX_HP)
	var r8t: int = r8h[0] if not r8h.is_empty() else -1
	check("R8", "hit-while-patrolling-chases-on-the-hit-tick", r8t > 0 and r8[r8t - 1].s == "PATROL"
		and r8[r8t].s == "CHASE" and not r8[r8t].vis, {"hit_tick": r8t,
			"before": r8[r8t - 1].s if r8t > 0 else "", "on": r8[r8t].s if r8t >= 0 else "",
			"visible": r8[r8t].vis if r8t >= 0 else null})
	# A10, CHANGE-BRIEF revision 3 (approved): the rock stops the great wolf's body, so the hit chase from the right
	# ends against the rock (body left edge x - 64 at x 328) and the player behind it is never seen; R1 never takes over
	# within the scenario's 200 ticks (the chase ends 180 ticks after the hit, at 218). Was: the wolf walked over the
	# rock, saw the player from it and telegraphed within one tick of the oracle's sighting (tick 69/70).
	var r8seen := first(r8, maxi(r8t, 0), func(r: Dictionary) -> bool: return r.vis)
	var r8stop := first(r8, maxi(r8t, 0) + 1, func(r: Dictionary) -> bool: return r.x >= r8[r8.find(r) - 1].x)
	var blind: Array = r8.slice(r8t, r8stop) if r8t > 0 and r8stop > r8t else []
	# Every tick from the hit until the rock stops it (no fixed length: A9 asked for 30+ blind ticks up to the sighting;
	# the chase from x 500 now reaches the rock in 29).
	var toward := blind.size() >= 2 and r8seen < 0
	for i in range(1, blind.size()):
		toward = toward and blind[i].s == "CHASE" and blind[i].f == -1 and blind[i].x < blind[i - 1].x
	check("R8", "chases-toward-the-player-without-line-of-sight-until-the-rock-stops-it", toward
		and r8stop > 0 and absf(r8[r8stop].x - ROCK_STOP_EDGE - ROCK_RIGHT) <= 1.0,
		{"blind_chase_ticks": blind.size(), "x_from_to": [blind[0].x, blind.back().x] if not blind.is_empty() else [],
			"stopped_tick": r8stop, "stopped_x": r8[r8stop].x if r8stop >= 0 else -1.0, "ever_visible": r8seen >= 0})
	var r8tel := first(r8, maxi(r8t, 0), func(r: Dictionary) -> bool: return r.s == "TELEGRAPH")
	var chase_to_end: bool = r8t > 0 and r8.slice(r8t).all(func(r: Dictionary) -> bool: return r.s == "CHASE")
	var held_at_rock: bool = r8stop > 0 and r8.slice(r8stop).all(
		func(r: Dictionary) -> bool: return absf(r.x - ROCK_STOP_EDGE - ROCK_RIGHT) <= 1.0)
	check("R8", "the-rock-holds-the-chase-and-r1-never-takes-over", chase_to_end and held_at_rock and r8tel < 0
		and r8seen < 0, {"chase": run_at(r8, r8t) if r8t > 0 else [], "telegraph_tick": r8tel,
			"oracle_visible_tick": r8seen, "runs": runs_text(r8)})
	var flag_kept: bool = chase_to_end and r8h.size() == 1 and r8.size() - r8t < GreatWolf.PROVOKED_TICKS \
		and r8.slice(r8t).all(func(r: Dictionary) -> bool: return r.wh)
	check("R8", "without-r1-the-hit-flag-stays-set-through-the-chase", flag_kept, {"hits": r8h,
		"telegraph_tick": r8tel, "flag_at_end": r8.back().wh, "ticks_since_hit": r8.size() - r8t if r8t > 0 else -1})

	# --- R8: a hit while pausing -> CHASE on the hit tick (the pause is cut short) ---
	var p8: Array = out.hit_in_pause.rows
	var p8h := hit_ticks(p8, GreatWolf.MAX_HP)
	var p8t: int = p8h[0] if not p8h.is_empty() else -1
	var p8run: Array = run_at(p8, p8t - 1) if p8t > 0 else []
	check("R8", "hit-while-pausing-chases-on-the-hit-tick", p8t > 0 and p8[p8t - 1].s == "IDLE" and p8[p8t - 1].vis
		and p8[p8t - 1].dist > 160.0 and p8run.size() == 3 and p8run[1] + p8run[2] == p8t
		and p8run[2] < GreatWolf.PAUSE_MAX_TICKS and p8[p8t].s == "CHASE", {"hit_tick": p8t, "pause_run": p8run,
			"on": p8[p8t].s if p8t >= 0 else "", "runs": runs_text(p8)})

	# --- R8: without R1, the chase ends 180 ticks after the (last) hit, then patrol ---
	for sc_name: String in ["provoked_expires", "hit_while_chasing"]:
		var e8: Array = out[sc_name].rows
		var e8h := hit_ticks(e8, GreatWolf.MAX_HP)
		var want_hits := 1 if sc_name == "provoked_expires" else 2
		var last_hit: int = e8h.back() if e8h.size() == want_hits else -1
		var first_hit: int = e8h[0] if e8h.size() == want_hits else -1
		var before_last: String = e8[last_hit - 1].s if last_hit > 0 else ""
		var right_state: bool = before_last == ("PATROL" if want_hits == 1 else "CHASE")
		var crun: Array = run_at(e8, first_hit) if first_hit > 0 else []
		var never_seen: bool = e8.all(func(r: Dictionary) -> bool: return not r.vis)
		var end := last_hit + GreatWolf.PROVOKED_TICKS
		var after: String = e8[end].s if last_hit > 0 and end < e8.size() else ""
		var id := "without-r1-chase-ends-180-ticks-after-the-hit" if want_hits == 1 \
			else "a-hit-while-chasing-restarts-the-180-ticks"
		check("R8", id, right_state and crun.size() == 3 and crun[0] == "CHASE" and crun[1] == first_hit
			and crun[1] + crun[2] == end and after == "PATROL" and never_seen and not e8[end].wh,
			{"hits": e8h, "before_last_hit": before_last, "chase": crun, "after": after,
				"ever_visible": not never_seen})

	# --- The playtest: the far side is no refuge. Standing still more than 400 px away and casting at the cooldown, the
	# player cannot finish the wolf before it is in range: it reaches R1 (TELEGRAPH, within 160 px) with HP left, and
	# within 2.5 s of the first hit. (From there a cast every 24 ticks staggers every 45-tick TELEGRAPH, R3: that is the
	# fight's skill, not this rule's.) ---
	# A10, CHANGE-BRIEF revision 3 (approved): the rock stops the great wolf's body, so from behind the rock's far side
	# (player x 60) the far side IS a refuge again: the hit chase ends against the rock, R1 never takes over, and the
	# player's casts finish the wolf without being hurt. Was: the wolf reached R1 (TELEGRAPH within 160 px) alive within
	# 150 ticks of the first hit (the 2026-12-08 playtest rule above).
	# A10 run 5, CHANGE-BRIEF revision 5 (approved rewrite): the rock stops fireballs too, so from the far side every
	# one of the 20 casts bursts on the rock: the wolf is never hit and never falls, never telegraphs, never passes the
	# rock, and the player is never hurt. Hiding is only defence. Was (run 3): "standing-still-at-the-far-side-the-rock-
	# stops-the-wolf-and-it-falls", the casts finishing the wolf at the rock (DEAD on tick 498).
	var fs: Array = out.far_shooter.rows
	var fsh := hit_ticks(fs, GreatWolf.MAX_HP)
	var fst := first(fs, 0, func(r: Dictionary) -> bool: return r.s == "TELEGRAPH")
	var fsdead := first(fs, 0, func(r: Dictionary) -> bool: return r.s == "DEAD")
	var fs_min_edge: float = fs.reduce(func(m: float, r: Dictionary) -> float: return minf(m, r.x), INF) \
		- ROCK_STOP_EDGE
	check("R8", "standing-still-at-the-far-side-the-rock-stops-her-fireballs-and-the-wolf", fsh.is_empty()
		and fs[0].dist > 400.0 and fst < 0 and fsdead < 0 and fs.back().hp == GreatWolf.MAX_HP
		and fs_min_edge >= ROCK_RIGHT - 1.0 and fs.back().php == fs[0].php, {"start_distance": fs[0].dist,
			"first_hit": fsh[0] if not fsh.is_empty() else -1, "telegraph_tick": fst, "dead_tick": fsdead,
			"wolf_hp_end": fs.back().hp, "body_left_edge_min": fs_min_edge, "player_hp": [fs[0].php, fs.back().php],
			"runs": runs_text(fs)})

	# --- R3 revised: interrupt once, then dodge ---
	var sr3: Array = out.still_in_range.rows
	var sh := hit_ticks(sr3, GreatWolf.MAX_HP)
	var tels := runs(sr3).filter(func(x: Array) -> bool: return x[0] == "TELEGRAPH")
	var hits_in := func(x: Array) -> Array: return sh.filter(func(t: int) -> bool: return t > x[1] and t <= x[1] + x[2])
	# The first telegraph: staggered on its hit tick (R3), red, not armoured.
	var t1: Array = tels[0] if tels.size() > 0 else []
	var t1_hits: Array = hits_in.call(t1) if t1.size() == 3 else []
	var t1_end: int = t1[1] + t1[2] if t1.size() == 3 else -1
	check("R3", "first-telegraph-red-and-staggered", t1.size() == 3 and not t1_hits.is_empty()
		and t1_end == t1_hits[0] and sr3[t1_end].s == "STAGGER"
		and sr3.slice(t1[1], t1_end).all(red_telegraph), {"telegraph": t1, "hits_in_it": t1_hits, "after": sr3[t1_end].s if t1_end > 0 else ""})
	# The next one: armoured, gold, a hit costs 1 HP and does not stagger, the LUNGE follows after 45 ticks.
	var t2: Array = tels[1] if tels.size() > 1 else []
	var t2_hits: Array = hits_in.call(t2) if t2.size() == 3 else []
	var t2_rows: Array = sr3.slice(t2[1], t2[1] + t2[2]) if t2.size() == 3 else []
	var gold: bool = not t2_rows.is_empty() and t2_rows.all(gold_telegraph)
	check("R3", "after-a-stagger-the-next-telegraph-is-gold-and-armoured", gold,
		{"telegraph": t2, "first_row": t2_rows[0] if not t2_rows.is_empty() else {}})
	var t2_end: int = t2[1] + t2[2] if t2.size() == 3 else -1
	var hp_ok: bool = not t2_hits.is_empty()
	for t: int in t2_hits:
		hp_ok = hp_ok and sr3[t].hp == sr3[t - 1].hp - 1 and sr3[t].s == "TELEGRAPH"
	check("R3", "a-hit-during-the-armoured-telegraph-costs-1-hp-and-does-not-stagger", hp_ok and t2[2] == 45
		and t2_end < sr3.size() and sr3[t2_end].s == "LUNGE", {"telegraph": t2, "hits_in_it": t2_hits,
			"after": sr3[t2_end].s if t2_end > 0 and t2_end < sr3.size() else ""})
	# The stagger lock is closed: the still caster is lunged (2 HP) by the armoured lunge, the wolf still alive.
	var lunge_run: Array = run_at(sr3, t2_end) if t2_end > 0 else []
	var hurt := first(sr3, maxi(t2_end, 0), func(r: Dictionary) -> bool: return r.php <= Tuning.MAX_HP - GreatWolf.LUNGE_DAMAGE)
	check("R3", "a-still-player-in-range-casting-on-every-cooldown-is-lunged", lunge_run.size() == 3
		and lunge_run[0] == "LUNGE" and hurt >= lunge_run[1] and hurt < lunge_run[1] + lunge_run[2] and sr3[hurt].hp > 0,
		{"lunge": lunge_run, "player_hurt_tick": hurt, "player_hp": sr3[hurt].php if hurt >= 0 else -1,
			"wolf_hp": sr3[hurt].hp if hurt >= 0 else -1})
	# After that armoured LUNGE and RECOVER: not armoured, red again, and a hit staggers.
	var t3: Array = tels[2] if tels.size() > 2 else []
	var t3_hits: Array = hits_in.call(t3) if t3.size() == 3 else []
	var t3_end: int = t3[1] + t3[2] if t3.size() == 3 else -1
	var rec: Array = run_at(sr3, t2_end + 24) if t2_end > 0 else []
	check("R3", "after-the-armoured-lunge-and-recover-the-next-telegraph-can-be-staggered", t3.size() == 3
		and rec.size() == 3 and rec[0] == "RECOVER" and not t3_hits.is_empty() and t3_end == t3_hits[0]
		and t3_end < sr3.size() and sr3[t3_end].s == "STAGGER" and sr3.slice(t3[1], t3_end).all(red_telegraph),
		{"recover": rec, "telegraph": t3, "hits_in_it": t3_hits, "runs": runs_text(sr3)})

	# --- R7: each fireball 1 HP; at 0 HP DEAD on the hit tick whatever the state ---
	var k: Array = out.ten_hits.rows
	var kh := hit_ticks(k, GreatWolf.MAX_HP)
	var kt: int = kh[9] if kh.size() >= 10 else -1
	var dead_to_end := kt >= 0 and k.slice(kt).all(func(r: Dictionary) -> bool: return r.s == "DEAD" and r.hp == 0)
	check("R7", "ten-hits-one-hp-each-then-dead-on-the-tenth", kh.size() == 10 and kt > 0 and k[kt - 1].s != "DEAD"
		and dead_to_end and k[kt - 1].hp == 1, {"hit_ticks": kh, "state_before_tenth": k[kt - 1].s if kt > 0 else ""})
	check("R7", "dead-once-and-the-room-shows-it", out.ten_hits.defeats == 1 and out.ten_hits.cleared
		and out.ten_hits.boss_down_text == "THE GREAT WOLF FALLS", {"defeats": out.ten_hits.defeats,
			"text": out.ten_hits.boss_down_text})
	for sc_name: String in ["kill_in_telegraph", "kill_in_lunge"]:
		var rows: Array = out[sc_name].rows
		var xs := hit_ticks(rows, 1)
		var xt: int = xs[0] if not xs.is_empty() else -1
		var want := "TELEGRAPH" if sc_name == "kill_in_telegraph" else "LUNGE"
		check("R7", sc_name.replace("_", "-") + "-dead-on-the-hit-tick", xt > 0 and rows[xt - 1].s == want
			and rows[xt].s == "DEAD" and rows.slice(xt).all(func(r: Dictionary) -> bool: return r.s == "DEAD"),
			{"hit_tick": xt, "before": rows[xt - 1].s if xt > 0 else "", "on": rows[xt].s if xt >= 0 else ""})

	# --- The seeded idle pause ---
	var pause := 0
	for r: Dictionary in a:
		if r.s == "CHASE":
			break
		if r.s == "IDLE":
			pause += 1
	var same: bool = JSON.stringify(out.approach.rows) == JSON.stringify(out.approach_again.rows)
	check("-", "seeded-pause-same-run-twice", same and pause >= GreatWolf.PAUSE_MIN_TICKS
		and pause <= GreatWolf.PAUSE_MAX_TICKS, {"idle_pause_ticks": pause, "identical": same})

	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
