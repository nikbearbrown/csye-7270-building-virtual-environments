extends SceneTree
## Exercise 2 check: your Selector (bt/bt_selector.gd). CHANGE-BRIEF.md "Exercise plan": a hit during TELEGRAPH leads
## to STAGGER; with nobody in sight the boss patrols.
## Through the real game loop: scenes/open.tscn and scenes/behind_rock.tscn, the shot fired by a key event
## (Input.parse_input_event), the boss's RandomNumberGenerator seeded. Nothing here ticks the tree or calls a node.
## It uses the whole tree (BossTree.build()) and so your Sequence from exercise 1; so that it does not depend on
## exercise 3, the attack branch's condition is a stand-in that reads only the distance.
## From fall-2026/zhefan-z/assignment-9/:
##   GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex2_selector.gd 60
## One PASS or FAIL line per assertion (a FAIL says what to fix), then "EXERCISE 2: N checks / F failures"; exit 1 on
## any failure.

const SEED := 7
const OPEN := "res://scenes/open.tscn"
const ROCK := "res://scenes/behind_rock.tscn"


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
		print("PASS ex2 %s %s" % [id, JSON.stringify(observed)])
	else:
		failures += 1
		print("FAIL ex2 %s: %s %s" % [id, hint, JSON.stringify(observed)])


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
	boss.tree = BossTree.build(boss.rng, stand_in())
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
	key(KEY_SPACE, false)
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


func runs_text(rows: Array) -> String:
	return ", ".join(runs(rows).map(func(x: Array) -> String: return "%s@%d x%d" % x))


func run() -> void:
	await process_frame
	# Nobody in sight: the player at the far left, behind the rock and 280 px away.
	var nobody := await play({"scene": ROCK, "player_x": 60.0, "length": 150, "events": []})
	# In range in the open; one shot (Space) fired on tick 2, landing during the first TELEGRAPH.
	var near := await play({"scene": OPEN, "player_x": 200.0, "length": 150,
		"events": [[2, KEY_SPACE, true], [4, KEY_SPACE, false]]})
	print("# nobody: %s" % runs_text(nobody))
	print("# near_hit: %s" % runs_text(near))

	var xs := nobody.map(func(r: Dictionary) -> float: return r.x)
	var all_patrol := nobody.all(func(r: Dictionary) -> bool: return r.s == "PATROL" and not r.vis)
	check("nobody-in-sight-patrols", all_patrol and xs.max() - xs.min() > 5.0,
		{"states": runs_text(nobody), "x_min_max": [xs.min(), xs.max()]},
		"with nobody in sight the boss did not patrol: your Selector must try its children in priority order and answer with the first that does not fail (Patrol is last, and never fails)")

	check("in-range-the-attack-comes-first", near[0].s == "TELEGRAPH", {"tick_0": near[0]},
		"with the player in range the boss did not telegraph: your Selector must try the attack branch before Patrol")

	var both := (nobody + near).filter(func(r: Dictionary) -> bool: return r.cmds.size() > 1)
	check("one-branch-acts-per-tick", both.is_empty(), {"ticks_with_more_than_one_command": both.size(),
		"first": both[0] if not both.is_empty() else {}},
		"the boss patrolled and telegraphed in one tick: your Selector must stop at the first child that does not fail")

	var hit := -1
	for i in range(1, near.size()):
		if near[i].hp < near[i - 1].hp:
			hit = i
			break
	var stagger := []
	for x: Array in runs(near):
		if hit >= 0 and x[1] == hit:
			stagger = x
	check("hit-during-telegraph-staggers", hit > 0 and near[hit - 1].s == "TELEGRAPH" and stagger.size() == 3
		and stagger[0] == "STAGGER" and stagger[2] == Boss.STAGGER_TICKS,
		{"hit_tick": hit, "before": near[hit - 1].s if hit > 0 else "", "run_from_hit_tick": stagger},
		"a hit during TELEGRAPH did not stagger the boss: your Selector must try the higher-priority Stagger branch again every tick, even while the attack branch is RUNNING")

	print("EXERCISE 2: %d checks / %d failures" % [count, failures])
	quit(1 if failures else 0)
