extends SceneTree
## A10 (CHANGE-BRIEF revision 6, read-the-move feedback), run at 30, 60 and 144. One fight on the open floor (test_mode,
## seed 9, the player placed at x 360, right of the rock, the great wolf at 560; she never moves), driven by clicks:
##   1. An ordinary hit: a fireball at room tick 2, which lands while the wolf patrols or chases. No text.
##   2. Its red wind-up: once the wolf's ai_state is TELEGRAPH and it is not armoured, she clicks on every tick a new
##      press can arrive until a fireball has hit; the wolf staggers and "INTERRUPT!" shows on the HUD on the tick it
##      enters STAGGER.
##   3. Its gold wind-up (the next one; R3 revised makes it armoured): the same clicking; the hit costs 1 HP, no stagger,
##      and "ARMOURED" shows on the tick the hit lands.
##   4. Each text goes away: it is on for MoveFeedback.LIFE_TICKS (45) ticks, then the HUD shows none.
## Reads only: the HUD's visible feedback text (ui/hud.gd feedback_text()), the great wolf's read-only ai_state, ai_hp
## and ai_armoured, its position (to aim). Input only: mouse motion and the left button through
## Input.parse_input_event. A press arrives at the start of the next frame, so at 30 fps two ticks share a frame.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_move_feedback.gd 60      # also 30 and 144
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const GROUND_TOP := 327.0
const SEED := 9
const LIFE := 45
const LIMIT := 900


class Sampler extends Node:
	var ticks := 0
	var text: Array[String] = []
	var state: Array[int] = []
	var hp: Array[int] = []
	var armoured: Array[bool] = []
	var wolf: GreatWolf
	var hud: Control

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		text.append(str(hud.call("feedback_text")))
		state.append(wolf.ai_state)
		hp.append(wolf.ai_hp)
		armoured.append(wolf.ai_armoured)
		ticks += 1


var results: Array[Dictionary] = []
var failures := 0
var _s: Sampler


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


## Ticks on which the text changed to a non-empty value: [{"tick", "text"}], and each one's run length.
func shows(text: Array[String]) -> Array:
	var out := []
	for t in text.size():
		var prev := text[t - 1] if t > 0 else ""
		if text[t] != "" and text[t] != prev:
			var n := 0
			while t + n < text.size() and text[t + n] == text[t]:
				n += 1
			out.append({"tick": t, "text": text[t], "ticks_on": n})
	return out


func run() -> void:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = 560.0
	var player: Player = room.get_node("Player")
	player.position = Vector2(360.0, GROUND_TOP)
	root.add_child(room)
	_s = Sampler.new()
	_s.wolf = wolf
	_s.hud = room.get_node("UI/HUD")
	root.add_child(_s)

	# Phases: "ordinary" (one click at tick 2), "red" (click while a red wind-up runs until it staggers),
	# "wait_gold", "gold" (click while the gold wind-up runs until a hit lands), "tail" (LIFE + 10 ticks), done.
	var phase := "ordinary"
	var down := false
	var last_t := -1
	var hp_at_gold := -1
	var tail_end := -1
	var red_hit_tick := -1
	var gold_hit_tick := -1
	while _s.ticks < LIMIT:
		var t := _s.ticks
		if t != last_t:
			last_t = t
			var aim := room.get_viewport().get_canvas_transform() * (wolf.global_position + Vector2(-16, -40))
			var st := wolf.ai_state
			var want_click := false
			match phase:
				"ordinary":
					want_click = t == 2
					if t > 2 and _s.hp.size() > 0 and _s.hp[-1] < GreatWolf.MAX_HP:
						phase = "red"
				"red":
					want_click = st == GreatWolf.State.TELEGRAPH and not wolf.ai_armoured
					if st == GreatWolf.State.STAGGER:
						red_hit_tick = t
						phase = "wait_gold"
				"wait_gold":
					if st == GreatWolf.State.TELEGRAPH and wolf.ai_armoured:
						hp_at_gold = wolf.ai_hp
						phase = "gold"
						want_click = true
				"gold":
					want_click = st == GreatWolf.State.TELEGRAPH
					if wolf.ai_hp < hp_at_gold:
						gold_hit_tick = t
						phase = "tail"
						tail_end = t + LIFE + 10
				"tail":
					if t >= tail_end:
						break
			if want_click:
				down = not down
				button(aim, down)
			elif down:
				down = false
				button(aim, false)
		await process_frame
	button(Vector2.ZERO, false)

	var all := shows(_s.text)
	var first_hit := -1
	for t in _s.hp.size():
		if _s.hp[t] < GreatWolf.MAX_HP:
			first_hit = t
			break
	var ordinary_state: String = GreatWolf.State.keys()[_s.state[first_hit]] if first_hit >= 0 else ""
	var before_red: Array = all.filter(func(e: Dictionary) -> bool: return red_hit_tick < 0 or e.tick < red_hit_tick - 2)
	check("an-ordinary-hit-shows-nothing", first_hit >= 0 and ordinary_state != "TELEGRAPH" and before_red.is_empty(),
		{"first_hit_tick": first_hit, "state_then": ordinary_state, "texts_before_the_red_wind_up": before_red})

	var stagger_tick := -1
	for t in range(1, _s.state.size()):
		if _s.state[t] == GreatWolf.State.STAGGER and _s.state[t - 1] != GreatWolf.State.STAGGER:
			stagger_tick = t
			break
	var interrupt: Array = all.filter(func(e: Dictionary) -> bool: return e.text == "INTERRUPT!")
	check("interrupt-shows-on-the-stagger-tick", stagger_tick > 0 and interrupt.size() == 1
		and interrupt[0].tick == stagger_tick, {"stagger_tick": stagger_tick, "interrupt": interrupt})

	var armoured: Array = all.filter(func(e: Dictionary) -> bool: return e.text == "ARMOURED")
	var gold_hp_tick := -1
	if hp_at_gold > 0:
		for t in _s.hp.size():
			if _s.armoured[t] and _s.hp[t] < hp_at_gold:
				gold_hp_tick = t
				break
	var gold_staggered := gold_hp_tick > 0 and _s.state.slice(gold_hp_tick, mini(gold_hp_tick + 5, _s.state.size())) \
		.has(GreatWolf.State.STAGGER)
	check("armoured-shows-on-the-gold-hit-tick-and-no-stagger", gold_hp_tick > 0 and armoured.size() == 1
		and armoured[0].tick == gold_hp_tick and not gold_staggered,
		{"gold_hit_tick": gold_hp_tick, "armoured": armoured, "staggered": gold_staggered})

	var lives := all.map(func(e: Dictionary) -> int: return e.ticks_on)
	var last_text := _s.text[-1] if not _s.text.is_empty() else "?"
	check("each-text-goes-away-after-45-ticks", all.size() == 2 and lives.all(func(n: int) -> bool: return n == LIFE)
		and last_text == "", {"shows": all, "text_at_the_end": last_text})

	room.queue_free()
	_s.queue_free()
	await process_frame
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures > 0 else 0)
