extends SceneTree
## A10 run 6 capture harness (CHANGE-BRIEF revision 6, prompt-6 step 2d), not a test: run in a WINDOW (no --headless),
## with --fixed-fps 60; it closes itself. Debug only, like the other capture harnesses under tests/. It sets fixtures and
## calls game code a test may not (use_scripted for her casts, Session.start() to open the tips card and the controls
## hint) so the shots are the same every run; the dash comes from a Shift key event (Input.parse_input_event), since
## `scripted` has no dash.
## Saves to <out>/ (each 640 x 360 frame, plus a 4x crop around the witch for the bars):
##   feel_bars_full        the boss room (player 360, wolf 500, seed 9) at tick 20: both bars full and lit.
##   feel_dash_trail       her third dash tick: the ghosts behind her (and feel_dash_trail_crop).
##   feel_bars_filling     40 ticks after the dash and a cast: both bars part-filled, icons dark.
##   feel_interrupt        the tick "INTERRUPT!" first shows (a cast during the red wind-up staggers it).
##   feel_armoured         the tick "ARMOURED" first shows (a cast during the gold wind-up).
##   feel_tips_card        a game started (Session.start()), the boss room loaded: the tips card.
##   feel_controls_hint    a game started, level 1 loaded: the controls hint at the bottom, at frame 30.
## Command line, from fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata <godot> --path walker-magic-zhefan --fixed-fps 60 --quit-after 4000 \
##       --script res://tests/capture_feel.gd -- --out=<absolute path>/screenshots

const GROUND_TOP := 327.0
const SEED := 9

var out := ""


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	call_deferred("run")


func run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	await boss_shots()
	await session_shots()
	quit(0)


func save(img: Image, name: String) -> void:
	img.save_png("%s/%s.png" % [out, name])
	print("SAVED %s/%s.png" % [out, name])


func grab() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


## A crop around the witch's head and the bars, enlarged 4x (nearest).
func crop(img: Image, player: Node2D, half: Vector2) -> Image:
	var c := (root.get_canvas_transform() * player.global_position) + Vector2(0, -76)   # the bars (CastReadyCue.OFFSET.y)
	var r := Rect2i(Vector2i(c - half), Vector2i(half * 2.0)).intersection(Rect2i(0, 0, img.get_width(), img.get_height()))
	var part := img.get_region(r)
	part.resize(r.size.x * 4, r.size.y * 4, Image.INTERPOLATE_NEAREST)
	return part


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func boss_shots() -> void:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = 500.0
	var player: Player = room.get_node("Player")
	player.position = Vector2(300.0, GROUND_TOP)
	player.use_scripted = true
	root.add_child(room)
	current_scene = room
	var hud: Control = room.get_node("UI/HUD")
	var t := 0
	var dash_tick := -1
	var taken := {}
	var last_text := ""
	while t < 900 and taken.size() < 5:
		if t == 24:
			key(KEY_SHIFT, true)   # dashes right, toward the open floor
		elif t == 27:
			key(KEY_SHIFT, false)
		if t == 34:
			player.scripted.aim = wolf.global_position + Vector2(-16, -28)
			player.scripted.cast_pressed = true
		if t > 80 and wolf.ai_state == GreatWolf.State.TELEGRAPH and player.cast_ready:
			player.scripted.aim = wolf.global_position + Vector2(-16, -40)
			player.scripted.cast_pressed = true
		await physics_frame
		t += 1
		if player.dashing and dash_tick < 0:
			dash_tick = t
		var text := str(hud.call("feedback_text"))
		var name := ""
		if t == 20:
			name = "feel_bars_full"
		elif dash_tick > 0 and t == dash_tick + 2:
			name = "feel_dash_trail"
		elif t == 74:
			name = "feel_bars_filling"
		elif text == "INTERRUPT!" and last_text != text and not taken.has("feel_interrupt"):
			name = "feel_interrupt"
		elif text == "ARMOURED" and last_text != text and not taken.has("feel_armoured"):
			name = "feel_armoured"
		last_text = text
		if name.is_empty():
			continue
		taken[name] = t
		var img := await grab()
		save(img, name)
		if name.begins_with("feel_bars") or name == "feel_dash_trail":
			save(crop(img, player, Vector2(60, 50) if name == "feel_dash_trail" else Vector2(24, 12)), name + "_crop")
	print("SHOTS %s" % JSON.stringify(taken))
	room.queue_free()
	current_scene = null
	await process_frame


func session_shots() -> void:
	Session.start()
	BestTime.path = ""
	change_scene_to_file("res://game/boss_room.tscn")
	for i in 20:
		await process_frame
	save(await grab(), "feel_tips_card")
	Session.end()
	Session.start()
	change_scene_to_file("res://game/main.tscn")
	for i in 30:
		await process_frame
	save(await grab(), "feel_controls_hint")
	Session.end()
