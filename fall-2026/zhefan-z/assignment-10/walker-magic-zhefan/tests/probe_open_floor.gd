extends SceneTree
## A10 run 5 probe (not a suite): with the rock stopping fireballs (CHANGE-BRIEF revision 5), which input-only recipes
## win the boss fight from the open floor? The player stands at player_x and casts every `every` ticks from tick 4
## (aim at tick c, press c + 2, release c + 4), aimed `lead` px ahead of the wolf. Prints one JSON line per recipe: the
## DEAD tick (-1 if the wolf did not fall in 1000 ticks), the player's HP at the end, whether she failed, the casts.

const GROUND_TOP := 327.0


class Sampler extends Node:
	var ticks := 0
	var dead := -1
	var player: Player
	var wolf: GreatWolf

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		if dead < 0 and wolf.ai_state == GreatWolf.State.DEAD:
			dead = ticks
		ticks += 1


var _mouse := Vector2.ZERO


func _initialize() -> void:
	call_deferred("run")


func mouse(at: Vector2, button: int) -> void:
	_mouse = at
	if button < 0:
		var m := InputEventMouseMotion.new()
		m.position = at
		m.global_position = at
		Input.parse_input_event(m)
		return
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = button == 1
	ev.position = at
	ev.global_position = at
	Input.parse_input_event(ev)


func one(px: float, wx: float, every: int, lead: float) -> Dictionary:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.position.x = wx
	var player: Player = room.get_node("Player")
	player.position = Vector2(px, GROUND_TOP)
	root.add_child(room)
	var s := Sampler.new()
	s.player = player
	s.wolf = wolf
	root.add_child(s)
	var last := -1
	while s.ticks < 1000 and (s.dead < 0 or s.ticks < s.dead + 3) and not player.is_failing:
		var t := s.ticks
		if t != last:
			last = t
			if t >= 4 and (t - 4) % every == 0:
				mouse(wolf.global_position + Vector2(wolf.facing * lead, -28.0), -1)
			elif t >= 6 and (t - 6) % every == 0:
				mouse(_mouse, 1)
			elif t >= 8 and (t - 8) % every == 0:
				mouse(_mouse, 0)
		await process_frame
	var out := {"px": px, "wx": wx, "every": every, "lead": lead, "dead": s.dead, "php": player.hp,
		"failed": player.is_failing, "ticks": s.ticks}
	mouse(_mouse, 0)
	room.queue_free()
	s.queue_free()
	await process_frame
	await process_frame
	return out


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


## The peek recipe: stand at out_x (the open side of the rock), cast every `every` ticks; while the wolf is in an
## armoured TELEGRAPH, or LUNGE, go behind the rock to hide_x; come back out when it is not.
func peek(px: float, wx: float, every: int, out_x: float, hide_x: float, hide_red: bool) -> Dictionary:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.position.x = wx
	var player: Player = room.get_node("Player")
	player.position = Vector2(px, GROUND_TOP)
	root.add_child(room)
	var s := Sampler.new()
	s.player = player
	s.wolf = wolf
	root.add_child(s)
	var last := -1
	var held := 0   # -1 A, 1 D
	var hides := 0
	var was_hiding := false
	while s.ticks < 1500 and (s.dead < 0 or s.ticks < s.dead + 3) and not player.is_failing:
		var t := s.ticks
		if t != last:
			last = t
			var st := wolf.ai_state
			var danger := (st == GreatWolf.State.TELEGRAPH and (wolf.ai_armoured or hide_red)) \
				or st == GreatWolf.State.LUNGE
			var goal := hide_x if danger else out_x
			if danger and not was_hiding:
				hides += 1
			was_hiding = danger
			var x := player.global_position.x
			var want := 0
			if x < goal - 2.0:
				want = 1
			elif x > goal + 2.0:
				want = -1
			if want != held:
				if held == 1: key(KEY_D, false)
				if held == -1: key(KEY_A, false)
				if want == 1: key(KEY_D, true)
				if want == -1: key(KEY_A, true)
				held = want
			if t >= 4 and (t - 4) % every == 0:
				mouse(wolf.global_position + Vector2(0.0, -28.0), -1)
			elif t >= 6 and (t - 6) % every == 0:
				mouse(_mouse, 1)
			elif t >= 8 and (t - 8) % every == 0:
				mouse(_mouse, 0)
		await process_frame
	var out := {"recipe": "peek", "px": px, "wx": wx, "every": every, "out_x": out_x, "hide_x": hide_x,
		"hide_red": hide_red, "dead": s.dead, "php": player.hp, "failed": player.is_failing, "hides": hides}
	key(KEY_A, false)
	key(KEY_D, false)
	mouse(_mouse, 0)
	room.queue_free()
	s.queue_free()
	await process_frame
	await process_frame
	return out


func run() -> void:
	if OS.get_cmdline_user_args().has("--peek1"):
		for px: float in [345.0, 60.0]:
			print(JSON.stringify(await peek(px, 500.0, 48, 345.0, 290.0, false)))
		quit(0)
		return
	if OS.get_cmdline_user_args().has("--peek"):
		for px: float in [60.0, 345.0]:
			for every: int in [44, 48]:
				for out_x: float in [345.0, 360.0]:
					for hide_x: float in [262.0, 290.0]:
						for hr: bool in [false, true]:
							print(JSON.stringify(await peek(px, 500.0, every, out_x, hide_x, hr)))
		quit(0)
		return
	var args := OS.get_cmdline_user_args()
	var pxs := [340.0, 360.0, 400.0, 450.0, 520.0, 600.0]
	var wxs := [500.0, 560.0, 620.0]
	if args.size() >= 2:
		pxs = [float(args[0])]
		wxs = [float(args[1])]
	for px: float in pxs:
		for wx: float in wxs:
			if absf(px - wx) < 100.0:
				continue
			for every: int in [44, 48]:
				for lead: float in [0.0, 30.0]:
					print(JSON.stringify(await one(px, wx, every, lead)))
	quit(0)
