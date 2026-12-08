extends SceneTree
## Exercise 3 check: your condition leaf, PlayerInRange (boss/player_in_range.gd). CHANGE-BRIEF.md "Exercise plan": in
## scenario 1 the boss telegraphs; in scenario 2, behind the rock, it does not.
## Through the real game loop: scenes/open.tscn (the player walked into range by key events, Input.parse_input_event)
## and scenes/behind_rock.tscn, the boss's RandomNumberGenerator seeded. Nothing here ticks the tree or calls a node.
## It uses the boss's own tree, so your Sequence (exercise 1) and Selector (exercise 2) as well.
## From fall-2026/zhefan-z/assignment-9/:
##   GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex3_condition.gd 60
## One PASS or FAIL line per assertion (a FAIL says what to fix), then "EXERCISE 3: N checks / F failures"; exit 1 on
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
		print("PASS ex3 %s %s" % [id, JSON.stringify(observed)])
	else:
		failures += 1
		print("FAIL ex3 %s: %s %s" % [id, hint, JSON.stringify(observed)])


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func play(sc: Dictionary) -> Array[Dictionary]:
	var scene: Node = load(sc.scene).instantiate()
	var boss: Boss = scene.get_node("Boss")
	var player: Node2D = scene.get_node("Player")
	boss.rng_seed = SEED
	player.position.x = sc.player_x
	root.add_child(scene)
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


func runs_text(rows: Array) -> String:
	return ", ".join(runs(rows).map(func(x: Array) -> String: return "%s@%d x%d" % x))


func run() -> void:
	await process_frame
	# Scenario 1: the player starts 240 px away in the open and walks right (D) into range.
	var open := await play({"scene": OPEN, "player_x": 100.0, "length": 120,
		"events": [[2, KEY_D, true], [50, KEY_D, false]]})
	# Scenario 2: the player stands behind the rock, within 160 px of the patrolling boss.
	var rock := await play({"scene": ROCK, "player_x": 200.0, "length": 200, "events": []})
	print("# open: %s" % runs_text(open))
	print("# behind_rock: %s" % runs_text(rock))

	var seen := -1
	for r: Dictionary in open:
		if r.vis and r.dist <= Boss.LUNGE_RANGE:
			seen = r.t
			break
	var tel := -1
	for r: Dictionary in open:
		if r.s == "TELEGRAPH":
			tel = r.t
			break
	check("in-range-and-in-sight-telegraphs", seen > 0 and tel >= seen and tel - seen <= 1,
		{"first_in_range_and_visible_tick": seen, "first_telegraph_tick": tel},
		"the boss never telegraphed with the player within 160 px and in sight: PlayerInRange must answer true then")

	var far_starts := []
	for x: Array in runs(open):
		if x[0] == "TELEGRAPH" and open[x[1]].dist > Boss.LUNGE_RANGE:
			far_starts.append({"tick": x[1], "dist": open[x[1]].dist})
	check("beyond-160-no-telegraph", far_starts.is_empty(), {"telegraph_starts_beyond_160": far_starts},
		"the boss telegraphed with the player beyond 160 px: PlayerInRange must check the distance as well")

	var closest: float = rock.map(func(r: Dictionary) -> float: return r.dist).min()
	var ever_seen := rock.any(func(r: Dictionary) -> bool: return r.vis)
	var tel_rock := rock.filter(func(r: Dictionary) -> bool: return r.s == "TELEGRAPH")
	check("behind-the-rock-no-telegraph", closest <= Boss.LUNGE_RANGE and not ever_seen and tel_rock.is_empty(),
		{"closest_px": closest, "ever_visible": ever_seen, "telegraph_ticks": tel_rock.size()},
		"the boss telegraphed through the rock: check line of sight, not only distance")

	print("EXERCISE 3: %d checks / %d failures" % [count, failures])
	quit(1 if failures else 0)
