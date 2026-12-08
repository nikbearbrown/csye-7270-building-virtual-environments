extends SceneTree
## Assignment 9, B5: the CPU price of the great wolf's behaviour tree, against CHANGE-BRIEF.md's budget (at most 4
## agents, at most 0.05 ms of CPU per agent per frame at 60 fps, debug view off). Not a pass/fail test: it prints one
## JSON line per measurement and a summary, and exits 1 only if the load was not what it claims.
## The Assignment 6 method (tests/cost_effects.gd): --fixed-fps gives every frame the same delta and lets frames run as
## fast as the CPU does, so the wall time between two process frames is the main thread's CPU time for one frame.
## Each case: a fresh scene, WARMUP frames, then MEASURE timed frames (the clock starts right before each await and
## stops right after it). One repeat per process; run it in three fresh processes (COST_RUN=1, 2, 3 rotates the case
## order so drift does not land on one case):
##   for n in 1 2 3; do COST_RUN=$n ./scripts/run-test.sh cost_boss.gd 60 300; cp logs/walker-magic-zhefan_cost_boss_60fps.log logs/walker-magic-zhefan_cost_boss_60fps_run$n.log; done
## Cases:
##   control      - an empty scene (the brief's empty-scene baseline: this loop and the engine's idle frame);
##   room_0       - the boss room with its great wolf removed (the room, the player, the HUD);
##   room_4       - the boss room with 4 great wolves (x 380, 450, 520, 560; seeds 9-12), all seeing the player
##                  in the open at x 340, so they patrol, approach, telegraph, lunge and recover; debug views off.
## Fixture (not gameplay): the player's HP is set very high so lunges never end the run.
## Per agent: (room_4 - control) / 4, the brief's comparison, which also charges the room to the wolves (an upper
## bound), and (room_4 - room_0) / 4, the wolves' own price. Headless: nothing is drawn.

const ROOM := "res://game/boss_room.tscn"
const WOLF := "res://features/boss/great_wolf.tscn"
const CASES := ["control", "room_0", "room_4"]
const WARMUP := 60
const MEASURE := 300
const WOLF_X := [380.0, 450.0, 520.0, 560.0]
const PLAYER_X := 340.0
const GROUND_TOP := 327.0
const BUDGET_US := 50.0

var load_ok := true


func _initialize() -> void:
	call_deferred("run")


func emit(d: Dictionary) -> void:
	print(JSON.stringify(d))


func stats(a: Array) -> Dictionary:
	var s := a.duplicate()
	s.sort()
	var n := s.size()
	var total := 0.0
	for v: float in s:
		total += v
	var mean := total / n
	var sq := 0.0
	for v: float in s:
		sq += (v - mean) * (v - mean)
	var sd := sqrt(sq / maxi(n - 1, 1))
	return {"n": n, "mean": snappedf(mean, 0.01), "sd": snappedf(sd, 0.01), "median": snappedf(s[n / 2], 0.01),
		"p5": snappedf(s[int(n * 0.05)], 0.01), "p95": snappedf(s[int(n * 0.95)], 0.01),
		"se": snappedf(sd / sqrt(n), 0.001)}


func setup(case: String) -> Dictionary:
	if case == "control":
		var empty := Node2D.new()
		root.add_child(empty)
		return {"scene": empty, "wolves": []}
	var room: Node = load(ROOM).instantiate()
	room.test_mode = true
	var first: GreatWolf = room.get_node("Level/GreatWolf")
	var wolves: Array[GreatWolf] = []
	if case == "room_0":
		room.get_node("Level").remove_child(first)
		first.free()
	else:
		wolves.append(first)
		for i in range(1, WOLF_X.size()):
			var w: GreatWolf = load(WOLF).instantiate()
			w.name = "GreatWolf%d" % (i + 1)
			room.get_node("Level").add_child(w)
			wolves.append(w)
		for i in wolves.size():
			wolves[i].position = Vector2(WOLF_X[i], GROUND_TOP)
			wolves[i].rng_seed = 9 + i
	var player: Player = room.get_node("Player")
	player.position = Vector2(PLAYER_X, GROUND_TOP)
	root.add_child(room)
	player.hp = 1000000
	for w in wolves:
		w.target = player
	return {"scene": room, "wolves": wolves}


func run() -> void:
	var run_n := maxi(int(OS.get_environment("COST_RUN")), 1)
	emit({"cost": "setup", "run": run_n, "warmup_frames": WARMUP, "measured_frames": MEASURE,
		"physics_ticks_per_second": Engine.physics_ticks_per_second, "budget_us_per_agent": BUDGET_US,
		"machine": {"cpu": OS.get_processor_name(), "logical_cores": OS.get_processor_count(),
			"os": "%s %s" % [OS.get_name(), OS.get_version()], "godot": Engine.get_version_info().string,
			"renderer": RenderingServer.get_video_adapter_name()}})
	var means := {}
	var ses := {}
	for k in CASES.size():
		var case: String = CASES[(k + run_n - 1) % CASES.size()]
		var s := setup(case)
		for i in WARMUP:
			await process_frame
		var wolves: Array = s.wolves
		var ticks0 := wolves.map(func(w: GreatWolf) -> int: return w.bb.tick_id)
		var states := {}
		var wall := []
		var physics := []
		for i in MEASURE:
			var t0 := Time.get_ticks_usec()
			await process_frame
			wall.append(float(Time.get_ticks_usec() - t0))
			physics.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1e6)
			for w: GreatWolf in wolves:
				states[GreatWolf.State.keys()[w.state]] = true
		var tree_ticks := []
		var debug_on := false
		for i in wolves.size():
			tree_ticks.append(wolves[i].bb.tick_id - ticks0[i])
			debug_on = debug_on or (wolves[i].get_node("DebugView") as Node2D).visible \
				or wolves[i].get_node("DebugView").is_physics_processing()
		var st := stats(wall)
		means[case] = st.mean
		ses[case] = st.se
		var row := {"cost": "case", "run": run_n, "case": case, "wall_us_per_frame": st,
			"engine_physics_us": stats(physics), "nodes_in_tree": get_node_count()}
		if case == "room_4":
			# The load: 4 wolves, one tree tick each per frame, doing more than patrol, debug views off.
			var ok: bool = wolves.size() == 4 and tree_ticks.all(func(n: int) -> bool: return n == MEASURE) \
				and states.size() >= 3 and not debug_on
			load_ok = load_ok and ok
			row["load"] = {"wolves": wolves.size(), "tree_ticks_each": tree_ticks, "states_seen": states.keys(),
				"debug_view_on": debug_on, "as_claimed": ok}
		emit(row)
		(s.scene as Node).queue_free()
		for i in 5:
			await process_frame

	var vs_control: float = (means.room_4 - means.control) / 4.0
	var vs_room: float = (means.room_4 - means.room_0) / 4.0
	var se_room: float = sqrt(ses.room_4 * ses.room_4 + ses.room_0 * ses.room_0) / 4.0
	emit({"cost": "per-agent", "run": run_n, "us_per_agent_per_frame_vs_empty_scene": snappedf(vs_control, 0.01),
		"us_per_agent_per_frame_vs_room_without_wolves": snappedf(vs_room, 0.01),
		"two_se_us": snappedf(2.0 * se_room, 0.01), "budget_us": BUDGET_US,
		"within_budget_vs_empty_scene": vs_control <= BUDGET_US})
	print("BOSS COST: run %d: %.2f us per agent per frame vs the empty scene, %.2f vs the room without wolves (budget %.0f); load %s"
		% [run_n, vs_control, vs_room, BUDGET_US, "as claimed" if load_ok else "NOT as claimed"])
	quit(0 if load_ok else 1)
