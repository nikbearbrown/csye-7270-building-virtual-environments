extends SceneTree
## Assignment 10 (CHANGE-BRIEF section 1, failure case 4, and the revision 2026-12-12 "Pause"): Esc during the great
## wolf's wind-up through the real loop of res://game/boss_room.tscn, at a pinned rate (run at 30, 60 and 144).
## Player 360, wolf 500 (in range and in sight at start, as test_boss_rules' hit_telegraph), seed 9, test_mode.
## Esc goes in through Input.parse_input_event on even ticks: pressed and released at tick 20 (mid-telegraph) and again
## at tick 50, so the game is paused for 30 ticks.
## Reads only: the wolf's read-only getters (ai_state, ai_hp), the wolf's and the player's positions, and the HUD's
## visible text. A Sampler (process_mode ALWAYS, process_physics_priority 1000) records every physics tick, paused or
## not; a tick is "paused" when the HUD shows PAUSED.
## Never ticks the tree or calls a condition, action or pause function.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_boss_pause.gd 60      # also 30 and 144
## Prints one line per assertion, "PASS" or "FAIL", the id and what was observed (JSON); then
## "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const GROUND_TOP := 327.0
const SEED := 9
const PAUSE_AT := 20
const RESUME_AT := 50
const LENGTH := 120


class Sampler extends Node:
	var ticks := 0
	var rows: Array[Dictionary] = []
	var player: Player
	var wolf: GreatWolf
	var hud: Control

	func _init() -> void:
		process_physics_priority = 1000
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _physics_process(_delta: float) -> void:
		rows.append({"t": ticks, "s": GreatWolf.State.keys()[wolf.ai_state], "hp": wolf.ai_hp,
			"w": wolf.global_position, "p": player.global_position, "hud": hud.call("message_text")})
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


func esc() -> void:
	for pressed in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = KEY_ESCAPE
		ev.physical_keycode = KEY_ESCAPE
		ev.pressed = pressed
		Input.parse_input_event(ev)


## [[state, first tick, length], ...], paused ticks marked "(paused)".
func runs(rows: Array) -> Array:
	var out := []
	for r: Dictionary in rows:
		var k: String = r.s + (" (paused)" if r.hud == "PAUSED" else "")
		if out.is_empty() or out.back()[0] != k:
			out.append([k, r.t, 0])
		out.back()[2] += 1
	return out


func run() -> void:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = 500.0
	var player: Player = room.get_node("Player")
	player.position = Vector2(360.0, GROUND_TOP)
	root.add_child(room)
	var s := Sampler.new()
	s.wolf = wolf
	s.player = player
	s.hud = room.get_node("UI/HUD")
	root.add_child(s)
	var sent := []
	while s.ticks < LENGTH:
		if s.ticks >= PAUSE_AT and sent.size() == 0:
			sent.append(s.ticks)
			esc()
		elif s.ticks >= RESUME_AT and sent.size() == 1:
			sent.append(s.ticks)
			esc()
		await process_frame
	var rows := s.rows.slice(0, LENGTH)
	var paused := rows.filter(func(r: Dictionary) -> bool: return r.hud == "PAUSED")
	var first_paused: int = paused[0].t if not paused.is_empty() else -1
	var obs_runs := runs(rows)

	check("esc-sent-on-the-planned-ticks", sent == [PAUSE_AT, RESUME_AT], {"sent_at": sent})
	check("esc-pauses-during-the-telegraph", first_paused > 0 and first_paused <= PAUSE_AT + 2
		and rows[first_paused].s == "TELEGRAPH" and rows[first_paused - 1].s == "TELEGRAPH",
		{"first_paused_tick": first_paused, "runs": obs_runs})
	check("paused-for-30-ticks", paused.size() == RESUME_AT - PAUSE_AT,
		{"paused_ticks": paused.size(), "runs": obs_runs})
	var frozen: bool = not paused.is_empty() and paused.all(func(r: Dictionary) -> bool:
		return r.s == "TELEGRAPH" and r.hp == paused[0].hp and r.w == paused[0].w and r.p == paused[0].p) \
		and paused[0].w == rows[first_paused - 1].w
	check("tree-frozen-while-paused-state-hp-positions", frozen, {"state": paused[0].s if paused else "",
		"wolf_x": paused[0].w.x if paused else 0.0, "player_x": paused[0].p.x if paused else 0.0})
	var tel := rows.filter(func(r: Dictionary) -> bool: return r.s == "TELEGRAPH" and r.hud != "PAUSED")
	var last_tel: int = tel.back().t if not tel.is_empty() else -1
	check("45-unpaused-telegraph-ticks-then-lunge", tel.size() == 45 and last_tel + 1 < rows.size()
		and rows[last_tel + 1].s == "LUNGE", {"unpaused_telegraph_ticks": tel.size(),
		"tick_after_last": rows[last_tel + 1].s if last_tel >= 0 and last_tel + 1 < rows.size() else ""})
	var lunge := rows.filter(func(r: Dictionary) -> bool: return r.s == "LUNGE")
	check("lunge-runs-24-after-resume", lunge.size() == 24 and lunge[0].hud == "", {"lunge_ticks": lunge.size()})
	check("esc-again-resumes-and-the-hud-clears", not paused.is_empty() and rows[paused.back().t + 1].hud == ""
		and rows.back().hud == "", {"hud_after": rows[paused.back().t + 1].hud if paused else "unpaused"})
	check("same-runs-as-the-30-tick-pause-predicts", obs_runs.size() >= 4 and obs_runs[0][0] == "TELEGRAPH"
		and obs_runs[1][0] == "TELEGRAPH (paused)" and obs_runs[1][2] == 30 and obs_runs[2][0] == "TELEGRAPH"
		and obs_runs[0][2] + obs_runs[2][2] == 45 and obs_runs[3][0] == "LUNGE", {"runs": obs_runs})

	room.queue_free()
	s.queue_free()
	await process_frame
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
