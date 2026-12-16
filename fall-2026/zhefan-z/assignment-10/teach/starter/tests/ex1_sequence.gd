extends SceneTree
## Exercise 1 check: your Sequence (bt/bt_sequence.gd). CHANGE-BRIEF.md "Exercise plan": with the player in range, the
## boss enters TELEGRAPH, then LUNGE, then RECOVER, in order.
## Through the real game loop: scenes/open.tscn, the player walked into range by key events (Input.parse_input_event),
## the boss's RandomNumberGenerator seeded. Nothing here ticks the tree or calls a node.
## So that it tests your Sequence and nothing else, the boss's tree is the attack branch alone
## (BossTree.attack_branch()) with a stand-in condition that reads only the distance: your Selector and your
## PlayerInRange are not used.
## From fall-2026/zhefan-z/assignment-9/:
##   GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_sequence.gd 60
## One PASS or FAIL line per assertion (a FAIL says what to fix), then "EXERCISE 1: N checks / F failures"; exit 1 on
## any failure.

const SEED := 7
const OPEN := "res://scenes/open.tscn"


## Records each tick after the boss has decided (process_physics_priority 1000): its state, every state commanded this
## tick, its x and HP, the player's x, and an oracle of its own: the distance and a ray from the boss's eye to the
## player's centre against the rock.
class Sampler extends Node:
	var ticks := 0
	var rows: Array[Dictionary] = []
	var boss: Boss
	var player: Node2D

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		var eye := boss.global_position + Vector2(Boss.EYE.x * boss.facing, Boss.EYE.y)
		var ray := PhysicsRayQueryParameters2D.create(eye, player.global_position + Boss.PLAYER_CENTRE, Boss.SIGHT_MASK)
		var seen := boss.get_world_2d().direct_space_state.intersect_ray(ray).is_empty()
		rows.append({"t": ticks, "s": Boss.State.keys()[boss.state],
			"cmds": boss.commands.map(func(c: int) -> String: return Boss.State.keys()[c]),
			"x": snappedf(boss.position.x, 0.01), "px": snappedf(player.position.x, 0.01),
			"dist": snappedf(boss.global_position.distance_to(player.global_position), 0.01), "vis": seen, "hp": boss.hp})
		ticks += 1


var failures := 0
var count := 0


func _initialize() -> void:
	call_deferred("run")


func check(id: String, passed: bool, observed: Dictionary, hint: String) -> void:
	count += 1
	if passed:
		print("PASS ex1 %s %s" % [id, JSON.stringify(observed)])
	else:
		failures += 1
		print("FAIL ex1 %s: %s %s" % [id, hint, JSON.stringify(observed)])


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


## The stand-in condition: distance only (not line of sight; exercise 3 is yours to write).
func stand_in() -> BTNode:
	return BTCondition.new("Player within 160 px? (check's stand-in)",
		func(bb: Blackboard) -> bool: return bb.facts[&"player_distance"] <= Boss.LUNGE_RANGE)


func play(sc: Dictionary) -> Array[Dictionary]:
	var scene: Node = load(sc.scene).instantiate()
	var boss: Boss = scene.get_node("Boss")
	var player: Node2D = scene.get_node("Player")
	boss.rng_seed = SEED
	player.position.x = sc.player_x
	root.add_child(scene)
	boss.tree = BossTree.attack_branch(stand_in())
	var sampler := Sampler.new()
	sampler.boss = boss
	sampler.player = player
	root.add_child(sampler)
	var pending: Array = sc.events.duplicate()
	while sampler.ticks < sc.length:
		while not pending.is_empty() and pending[0][0] <= sampler.ticks:
			var e: Array = pending.pop_front()
			key(e[1], e[2])
		await process_frame
	key(KEY_D, false)
	var rows := sampler.rows.slice(0, sc.length)
	scene.queue_free()
	sampler.queue_free()
	await process_frame
	await process_frame
	return rows


## [[state, first tick, ticks], ...]
func runs(rows: Array) -> Array:
	var out := []
	for r: Dictionary in rows:
		if out.is_empty() or out.back()[0] != r.s:
			out.append([r.s, r.t, 0])
		out.back()[2] += 1
	return out


func run() -> void:
	await process_frame
	# The player starts 240 px from the boss and walks right (D) into range.
	var rows := await play({"scene": OPEN, "player_x": 100.0, "length": 220,
		"events": [[2, KEY_D, true], [50, KEY_D, false]]})
	var rr := runs(rows)
	print("# runs: %s" % ", ".join(rr.map(func(x: Array) -> String: return "%s@%d x%d" % x)))

	var in_range := -1
	for r: Dictionary in rows:
		if r.dist <= Boss.LUNGE_RANGE:
			in_range = r.t
			break
	var acted_early := rows.filter(func(r: Dictionary) -> bool: return r.dist > Boss.LUNGE_RANGE and not r.cmds.is_empty())
	check("stops-at-a-failing-condition", in_range > 0 and acted_early.is_empty(),
		{"first_in_range_tick": in_range, "ticks_acting_out_of_range": acted_early.size()},
		"the boss acted with the player out of range: your Sequence must stop at the first child that fails and answer FAILURE")

	var tel := -1
	for r: Dictionary in rows:
		if r.s == "TELEGRAPH":
			tel = r.t
			break
	check("telegraph-when-in-range", in_range > 0 and tel >= in_range and tel - in_range <= 1,
		{"first_in_range_tick": in_range, "first_telegraph_tick": tel},
		"the boss never entered TELEGRAPH with the player in range: your Sequence must tick its children in order, the condition first, then Telegraph")

	var starts := 0
	for x: Array in rr:
		if x[0] == "RECOVER":
			break
		if x[0] == "TELEGRAPH":
			starts += 1
	check("telegraph-never-restarts", starts == 1, {"telegraph_starts_before_recover": starts},
		"TELEGRAPH restarted every tick: your Sequence forgets which child was RUNNING" if starts > 1
		else "TELEGRAPH never started, so it cannot finish: see telegraph-when-in-range")

	var i := -1
	for k in rr.size():
		if rr[k][0] == "TELEGRAPH":
			i = k
			break
	var cycle: Array = rr.slice(i, i + 3) if i >= 0 else []
	var want := [["TELEGRAPH", Boss.TELEGRAPH_TICKS], ["LUNGE", Boss.LUNGE_TICKS], ["RECOVER", Boss.RECOVER_TICKS]]
	var ok := cycle.size() == 3
	for k in cycle.size():
		ok = ok and cycle[k][0] == want[k][0] and cycle[k][2] == want[k][1]
	check("telegraph-then-lunge-then-recover", ok, {"cycle": cycle, "want": want},
		"the boss did not go TELEGRAPH (45 ticks), LUNGE (24), RECOVER (40) in order: a child that answers RUNNING must be ticked again next tick, and one that answers SUCCESS hands over to the next child in the same tick")

	print("EXERCISE 1: %d checks / %d failures" % [count, failures])
	quit(1 if failures else 0)
