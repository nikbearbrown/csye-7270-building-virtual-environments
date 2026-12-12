extends SceneTree
## A10 run 4 capture harness (prompt-4 steps 9 and 10), not a test: run in a WINDOW (no --headless), it closes itself.
## Debug only, like the other capture harnesses under tests/. It drives the player through `use_scripted` (a fixture,
## as tests/capture_scene.gd does) so the real mouse cannot change a shot.
##
## Mode "shots" (with --fixed-fps 60): res://game/boss_room.tscn, test_mode, seed 9, player 360, wolf 500, a cast every
## 48 ticks from tick 2 aimed at the wolf. Saves the 640 x 360 frame (and a 2x copy) to <out>/ at: the start, the
## first red telegraph, a fireball in flight, the stagger, the gold (armoured) telegraph, the lunge. At the gold
## telegraph it also pauses the tree and saves the same frame with the player hidden, with the great wolf hidden and with
## the rock's look hidden, so tools/measure_contrast.py can find each sprite's pixels and the cave behind it, and the
## rock's drawn outline can be compared with its collider (x 272-328, y 227-327).
## Mode "level1" (with --fixed-fps 60): the same three frames in res://game/main.tscn (Assignment 7's look, no 3D
## backdrop), the player placed at x 760 so the small wolf (x 860) is in view, for the same contrast measurement.
## Mode "wolves" (A10 run 5, with --fixed-fps 60): one stride of each wolf's run cycle, four frames each at the clip's
## quarter times, cropped around the wolf and enlarged 4x (nearest), plus a strip of the four: the small wolf
## patrolling in res://game/main.tscn (player at x 600, out of its reach), the great wolf patrolling in
## res://game/boss_room.tscn (player at x 60, hidden behind the rock) and chasing (player at 340 in the open, the wolf
## moved to 560 as in test_boss_rules' chase_on_sight: the wolf pauses 24 ticks, then chases). Saved as <out>/runcycle_<wolf>_f<0-3>.png and runcycle_<wolf>_strip.png.
## A10 run 5: at the fireball frame, "shots" also saves <prefix>_no_fireball (every Fireball hidden) for the fireball's
## contrast. Mode "title" (with --fixed-fps 60): res://game/title.tscn after 90 frames, saved as title.png.
## "time" takes --scene=boss (default), level1 (the player runs between x 620 and 1180, clear of the pit) or title.
## Mode "time": vsync off, no frame cap; the player runs left and right across the room for 6 s; after a 1 s warm-up it
## records every frame's wall-clock time and the root viewport's measured CPU and GPU render time, and prints them.
##
## Command line, from fall-2026/zhefan-z/assignment-10/ (window opens for a few seconds and closes):
##   <godot> --path walker-magic-zhefan --fixed-fps 60 --quit-after 2000 --script res://tests/capture_backdrop.gd \
##       -- --mode=shots --out=../screenshots [--no-backdrop]
##   <godot> --path walker-magic-zhefan --quit-after 200000 --script res://tests/capture_backdrop.gd -- --mode=time \
##       [--no-backdrop]

const GROUND_TOP := 327.0
const SEED := 9

var args := {}


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			args[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
		elif a.begins_with("--"):
			args[a.substr(2)] = true
	call_deferred("run")


func run() -> void:
	print("ADAPTER %s | %s | %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor(),
		RenderingServer.get_current_rendering_method()])
	print("BACKDROP %s" % ("off" if args.has("no-backdrop") else "on"))
	if args.get("mode", "shots") == "time":
		await measure_time()
	elif args.get("mode") == "level1":
		await level1_shots()
	elif args.get("mode") == "wolves":
		await wolf_strides()
	elif args.get("mode") == "title":
		await title_shot()
	else:
		await shots()
	quit(0)


func load_room(player_x: float) -> Node:
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.rng_seed = SEED
	wolf.position.x = 500.0
	var player: Player = room.get_node("Player")
	player.position = Vector2(player_x, GROUND_TOP)
	player.use_scripted = true
	root.add_child(room)
	current_scene = room
	return room


func save(img: Image, out: String, name: String) -> void:
	img.save_png("%s/%s.png" % [out, name])
	var big := img.duplicate() as Image
	big.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	big.save_png("%s/%s@2x.png" % [out, name])
	print("SAVED %s/%s.png" % [out, name])


func grab() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func shots() -> void:
	var out: String = args.get("out", "user://")
	var tag := "flat_" if args.has("no-backdrop") else ""
	DirAccess.make_dir_recursive_absolute(out)
	var room := load_room(360.0)
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	var player: Player = room.get_node("Player")
	var taken := {}
	var t := 0
	var last_state := -1
	while t < 400 and taken.size() < 6:
		if t >= 2 and (t - 2) % 48 == 0:
			player.scripted.aim = wolf.global_position + Vector2(-16, -28)
			player.scripted.cast_pressed = true
		await physics_frame
		var st := wolf.ai_state
		var name := ""
		if t == 12 and not taken.has("start"):
			name = "start"
		elif st == GreatWolf.State.TELEGRAPH and not wolf.ai_armoured and not taken.has("telegraph_red") and t > 20:
			name = "telegraph_red"
		elif st == GreatWolf.State.STAGGER and last_state != GreatWolf.State.STAGGER and not taken.has("stagger"):
			name = "stagger"
		elif st == GreatWolf.State.TELEGRAPH and wolf.ai_armoured and not taken.has("telegraph_gold") and t > 0:
			name = "telegraph_gold"
		elif st == GreatWolf.State.LUNGE and not taken.has("lunge"):
			name = "lunge"
		elif not taken.has("fireball") and room.get_children().any(func(c: Node) -> bool: return c is Fireball) and t > 60:
			name = "fireball"
		last_state = st
		t += 1
		if name.is_empty():
			continue
		taken[name] = t
		var img := await grab()
		save(img, out, "%sboss_%s" % [tag, name])
		if name == "fireball":
			paused = true
			var balls := room.get_children().filter(func(c: Node) -> bool: return c is Fireball)
			for b: Node2D in balls:
				b.visible = false
			save(await grab(), out, "%sboss_%s_no_fireball" % [tag, name])
			for b: Node2D in balls:
				b.visible = true
			paused = false
		if name == "telegraph_gold":
			paused = true
			player.visible = false
			save(await grab(), out, "%sboss_%s_no_player" % [tag, name])
			player.visible = true
			wolf.visible = false
			save(await grab(), out, "%sboss_%s_no_wolf" % [tag, name])
			wolf.visible = true
			var look: Node2D = room.get_node("Level/Rock/Look")
			look.visible = false
			save(await grab(), out, "%sboss_%s_no_rock" % [tag, name])
			look.visible = true
			print("POS player %s wolf %s facing %d" % [player.global_position, wolf.global_position, wolf.facing])
			paused = false
	print("SHOTS %s" % JSON.stringify(taken))


func level1_shots() -> void:
	var out: String = args.get("out", "user://")
	DirAccess.make_dir_recursive_absolute(out)
	var room: Node = load("res://game/main.tscn").instantiate()
	room.test_mode = true
	var player: Player = room.get_node("Player")
	player.position = Vector2(760.0, GROUND_TOP)
	player.use_scripted = true
	root.add_child(room)
	current_scene = room
	var wolf: Node2D = room.get_node("Level/Wolf")
	for i in 40:
		await physics_frame
	paused = true
	save(await grab(), out, "level1_a7")
	player.visible = false
	save(await grab(), out, "level1_a7_no_player")
	player.visible = true
	wolf.visible = false
	save(await grab(), out, "level1_a7_no_wolf")
	wolf.visible = true
	print("POS player %s wolf %s" % [player.global_position, wolf.global_position])
	paused = false


func measure_time() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var scene: String = args.get("scene", "boss")
	var lo := 110.0
	var hi := 530.0
	var player: Player = null
	if scene == "level1":
		var level: Node = load("res://game/main.tscn").instantiate()
		level.test_mode = true
		player = level.get_node("Player")
		player.position = Vector2(620.0, GROUND_TOP)
		player.use_scripted = true
		root.add_child(level)
		current_scene = level
		lo = 630.0
		hi = 1170.0
	elif scene == "title":
		var title: Node = load("res://game/title.tscn").instantiate()
		root.add_child(title)
		current_scene = title
	else:
		var room := load_room(100.0)
		player = room.get_node("Player")
	print("SCENE %s" % scene)
	var vp := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var start := Time.get_ticks_usec()
	var last := start
	var frames: Array[float] = []
	var cpu: Array[float] = []
	var gpu: Array[float] = []
	while true:
		await process_frame
		var now := Time.get_ticks_usec()
		var elapsed := (now - start) / 1e6
		if elapsed > 7.0:
			break
		# Run between x 100 and 540, so the backdrop's camera keeps moving.
		if player and player.global_position.x < lo:
			player.scripted.move = 1.0
		elif player and player.global_position.x > hi:
			player.scripted.move = -1.0
		if elapsed > 1.0:
			frames.append((now - last) / 1000.0)
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp))
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
		last = now
	print("TIME frames=%d %s" % [frames.size(), JSON.stringify({"frame_ms": stats(frames), "render_cpu_ms": stats(cpu),
		"render_gpu_ms": stats(gpu)})])


func stats(a: Array[float]) -> Dictionary:
	var s := a.duplicate()
	s.sort()
	var n := s.size()
	if n == 0:
		return {}
	var total := 0.0
	for v in s:
		total += v
	return {"mean": snappedf(total / n, 0.001), "median": snappedf(s[n / 2], 0.001),
		"p95": snappedf(s[int(n * 0.95)], 0.001), "p99": snappedf(s[int(n * 0.99)], 0.001),
		"max": snappedf(s[n - 1], 0.001), "fps_mean": snappedf(1000.0 / (total / n), 0.1) if total > 0 else 0.0}


## A10 run 5: the run-cycle frames. `ticks`: the four tick offsets (from the first tick in `state_clip`) to save.
func wolf_strides() -> void:
	var out: String = args.get("out", "user://")
	DirAccess.make_dir_recursive_absolute(out)
	# The small wolf, level 1.
	var level: Node = load("res://game/main.tscn").instantiate()
	level.test_mode = true
	var p1: Player = level.get_node("Player")
	p1.position = Vector2(600.0, GROUND_TOP)
	p1.use_scripted = true
	root.add_child(level)
	current_scene = level
	var small: Node2D = level.get_node("Level/Wolf")
	await stride(small, "patrol", [0, 9, 18, 27], Vector2(56, 52), out, "runcycle_small_wolf", 30)
	level.queue_free()
	await process_frame
	# The great wolf, patrolling (player hidden behind the rock) and chasing (player in the open).
	for case: Array in [[60.0, 500.0, "patrol", [0, 12, 24, 36], "runcycle_great_wolf_patrol"],
			[340.0, 560.0, "chase", [0, 6, 12, 18], "runcycle_great_wolf_chase"]]:
		var room := load_room(case[0])
		var great: Node2D = room.get_node("Level/GreatWolf")
		great.position.x = case[1]
		case.remove_at(1)
		await stride(great, case[1], case[2], Vector2(112, 96), out, case[3], 0)
		room.queue_free()
		await process_frame


func stride(wolf: Node2D, clip: String, offsets: Array, half: Vector2, out: String, name: String, warmup: int) -> void:
	var ap := wolf.get_node("AnimationPlayer") as AnimationPlayer
	for i in warmup:
		await physics_frame
	var first := -1
	var t := 0
	var frames: Array[Image] = []
	while t < 400 and frames.size() < offsets.size():
		await physics_frame
		if ap.current_animation == clip and first < 0:
			first = t
		if first >= 0 and (t - first) in offsets:
			var img := await grab()
			var at := wolf.get_viewport().get_canvas_transform() * wolf.global_position
			var rect := Rect2i(Vector2i(at - Vector2(half.x, half.y * 1.6)), Vector2i(half * 2.0))
			rect = rect.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
			var crop := img.get_region(rect)
			crop.resize(crop.get_width() * 4, crop.get_height() * 4, Image.INTERPOLATE_NEAREST)
			crop.save_png("%s/%s_f%d.png" % [out, name, frames.size()])
			print("SAVED %s/%s_f%d.png tick %d clip_pos %.3f wolf %s" % [out, name, frames.size(), t,
				ap.current_animation_position, wolf.global_position])
			frames.append(crop)
		t += 1
	if frames.is_empty():
		print("NO FRAMES %s (clip %s never played)" % [name, clip])
		return
	var w := frames[0].get_width()
	var h := frames[0].get_height()
	var strip := Image.create(w * frames.size() + 4 * (frames.size() - 1), h, false, frames[0].get_format())
	strip.fill(Color(0.1, 0.1, 0.1))
	for i in frames.size():
		strip.blit_rect(frames[i], Rect2i(Vector2i.ZERO, Vector2i(w, h)), Vector2i(i * (w + 4), 0))
	strip.save_png("%s/%s_strip.png" % [out, name])
	print("SAVED %s/%s_strip.png" % [out, name])


## A10 run 5: the title screen, for the before/after look.
func title_shot() -> void:
	var out: String = args.get("out", "user://")
	DirAccess.make_dir_recursive_absolute(out)
	var title: Node = load("res://game/title.tscn").instantiate()
	root.add_child(title)
	current_scene = title
	for i in 90:
		await process_frame
	save(await grab(), out, "title")
