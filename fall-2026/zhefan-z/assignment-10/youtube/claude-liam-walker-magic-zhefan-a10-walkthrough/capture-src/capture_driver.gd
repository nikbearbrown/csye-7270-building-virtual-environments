extends SceneTree
## A10 film capture driver (agent), for an ISOLATED copy of walker-magic-zhefan (`git archive`); never added to the
## game itself. It plays the finished game FROM LAUNCH, the project's main scene (the title), through Godot's normal
## input path only: key events, mouse motion and mouse clicks through Input.parse_input_event, as the A10 tests do.
## In a real window the game aims at the OS cursor (get_global_mouse_position), so each aim also moves the cursor
## there with Input.warp_mouse (the A9 film's method); the cursor is put back when the take ends.
## It never ticks the tree, calls a decision, transition, damage or save function, sets a position, or uses the
## player's scripted-input hook. No fixtures: the game starts as a player starts it.
## Reads, to choose its inputs: the current scene, the focus owner, the story scene's lines, the HUD's text, positions,
## the small wolf's HP, the great wolf's read-only ai_state / ai_armoured / ai_hp, the player's HP and her read-only
## cast_ready / dash_ready.
## Saving: the title's Start sets user://best_time.json, as in play. The capture runs with APPDATA pointed at a scratch
## folder (E:/7270/scratch-appdata), so user:// is not Zhefan's real save folder; the driver refuses to run otherwise.
## Take "session" first removes the scratch best_time.json so the end screen shows a NEW BEST; take "relaunch" (a new
## process) keeps it, so the title shows the best time that survived the quit. Take "chase" (a third process) skips
## the story scenes with Esc and shows the great wolf's sight chase and hit chase with the debug view on, then leaves
## through the pause menu's Title button.
##   godot --path <copy> --script res://capture_driver.gd --write-movie <dir>/f.png --fixed-fps 60 \
##         --resolution 3840x2160 -- <take> <out_dir>
## Writes <out_dir>/<take>-inputs.jsonl (every input, with its frame), <take>-ticks.jsonl (one row per frame) and
## <take>-marks.jsonl (named moments, with their frame), then judges the take and prints "TAKE <take>: OK|FAIL | ...".
## Quit is pressed on the title as the last input; a failed take quits 1 instead.

const Door := preload("res://tests/front_door.gd")
const Fight := preload("res://tests/save_fight.gd")
const SAVE := "user://best_time.json"
const OUT_X := 345.0    # just right of the rock (its collider spans x 272-328)
const HIDE_X := 290.0   # overlapping the rock
const STAND_X := 400.0  # the dying attempt: in the open, in the wolf's path

var take := ""
var out_dir := ""
var frame := 0
var inputs: Array[Dictionary] = []
var marks: Array[Dictionary] = []
var rows: Array[Dictionary] = []
var _mouse := Vector2.ZERO
var _held := {}
var headless := false
var cursor_was := Vector2i.ZERO
var ok_flags := {}


class Counter extends Node:
	var on_frame: Callable

	func _init() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		on_frame.call()


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	take = args[0] if args.size() > 0 else ""
	out_dir = args[1] if args.size() > 1 else "user://"
	headless = DisplayServer.get_name() == "headless"
	call_deferred("run")


# --- input (logged) ---

func log_input(rec: Dictionary) -> void:
	rec["frame"] = frame
	inputs.append(rec)


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	if pressed:
		_held[code] = true
	else:
		_held.erase(code)
	log_input({"action": "key", "key": OS.get_keycode_string(code), "pressed": pressed})


func tap(code: Key) -> void:
	key(code, true)
	await frames(3)
	key(code, false)
	await frames(2)


func frames(n: int) -> void:
	for i in n:
		await process_frame


## Aim at a world position of the current 2D scene: canvas (camera) transform, then the window's stretch transform.
func aim_world(world: Vector2) -> void:
	var vp := root
	var canvas := vp.get_canvas_transform() * world
	_mouse = root.get_final_transform() * canvas
	if not headless:
		Input.warp_mouse(_mouse)
	var m := InputEventMouseMotion.new()
	m.position = _mouse
	m.global_position = _mouse
	Input.parse_input_event(m)
	log_input({"action": "aim", "world": [snappedf(world.x, 0.1), snappedf(world.y, 0.1)],
		"window": [snappedf(_mouse.x, 0.1), snappedf(_mouse.y, 0.1)]})


func click(pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = _mouse
	ev.global_position = _mouse
	Input.parse_input_event(ev)
	log_input({"action": "click", "pressed": pressed})


func release_all() -> void:
	for code: Key in _held.keys():
		key(code, false)


func mark(name: String, extra := {}) -> void:
	var m := {"mark": name, "frame": frame}
	m.merge(extra)
	marks.append(m)
	print("MARK %s %d %s" % [name, frame, JSON.stringify(extra)])


# --- what is on screen ---

func scene_path() -> String:
	return current_scene.scene_file_path if current_scene else ""


func story() -> Node:
	return current_scene.get_node_or_null("Story") if current_scene else null


func story_open() -> bool:
	var st := story()
	return st != null and st.visible


func story_line() -> Array:
	var st := story()
	if st == null or not st.visible:
		return []
	return [st.speaker_text(), st.line_text()]


func focus_name() -> String:
	var f := root.gui_get_focus_owner()
	return str(f.name) if f else ""


func hud() -> Control:
	return current_scene.get_node_or_null("UI/HUD") if current_scene else null


func wait_scene(path: String, limit := 120) -> bool:
	for i in limit:
		if scene_path() == path:
			await frames(2)
			return true
		await frames(1)
	return false


func wait_story(open := true, limit := 180) -> bool:
	for i in limit:
		if story_open() == open:
			return true
		await frames(1)
	return false


## Reads every open line of a story scene: holds each for `hold` frames, then any key (X) advances.
func read_story(hold: int, tag: String) -> Array:
	var seen := []
	while story_open():
		var line := story_line()
		seen.append(line)
		mark("%s-line" % tag, {"line": line})
		await frames(hold)
		await tap(KEY_X)
		await frames(6)
	return seen


func sample() -> void:
	frame += 1
	var r := {"f": frame, "scene": scene_path().get_file(), "paused": paused}
	var cs := current_scene
	if cs:
		var p := cs.get_node_or_null("Player")
		if p and p is Node2D:
			r["px"] = snappedf(p.global_position.x, 0.01)
			r["py"] = snappedf(p.global_position.y, 0.01)
			r["php"] = p.get("hp")
		var w := cs.get_node_or_null("Level/GreatWolf")
		if w:
			r["s"] = GreatWolf.State.keys()[w.ai_state]
			r["arm"] = w.ai_armoured
			r["whp"] = w.ai_hp
			r["wx"] = snappedf(w.global_position.x, 0.01)
		var h := hud()
		if h:
			r["msg"] = str(h.call("message_text"))
			if h.has_method("feedback_text"):
				r["fb"] = str(h.call("feedback_text"))
	r["focus"] = focus_name()
	r["story"] = story_line()
	rows.append(r)


# --- the takes ---

func run() -> void:
	Controls.ensure()
	if not Fight.backstop_on():
		printerr("REFUSED: user:// is the real save folder (%s); run with APPDATA pointed at the scratch folder"
			% OS.get_user_data_dir())
		quit(3)
		return
	cursor_was = DisplayServer.mouse_get_position()
	var c := Counter.new()
	c.on_frame = sample
	root.add_child(c)
	var ok := false
	# Launch: with --script the driver is the main loop, so it loads the project's main scene itself, as the engine
	# does at launch (tests/test_session.gd does the same).
	change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))
	match take:
		"session":
			for f in [SAVE, SAVE + ".tmp", "user://best_time.corrupt.json"]:
				if FileAccess.file_exists(f):
					DirAccess.remove_absolute(f)
			ok = await take_session()
		"relaunch":
			ok = await take_relaunch()
		"chase":
			ok = await take_chase()
		_:
			printerr("unknown take '%s' (session, relaunch, chase)" % take)
			quit(2)
			return
	finish(ok)


func finish(ok: bool) -> void:
	release_all()
	click(false)
	write_logs()
	print("TAKE %s: %s | frames %d | %s" % [take, "OK" if ok else "FAIL", frame, JSON.stringify(ok_flags)])
	if not headless:
		Input.warp_mouse(Vector2(cursor_was - DisplayServer.window_get_position()))
	if not ok:
		quit(1)
		return
	# The last input: Quit on the title, as a player quits. The title quits the game itself.
	if scene_path() == Door.TITLE:
		await frames(2)
		quit_from_title()
	else:
		quit(0)


func quit_from_title() -> void:
	# Down from Start to 3D Gallery, then to Quit; hold so the focus can be seen; Enter.
	await tap(KEY_DOWN)
	await frames(20)
	await tap(KEY_DOWN)
	await frames(40)
	mark("quit-focused", {"focus": focus_name()})
	write_logs()
	await tap(KEY_ENTER)
	await frames(120)
	# The title should have quit the game by now; if not, say so.
	printerr("Quit did not end the game")
	quit(4)


## From launch: the title, the opening scene, level 1, the boss room (the tips card, the before scene), a deliberate
## defeat and the room's own restart, then a fight won with the skills, the after scene, the end screen, the title.
func take_session() -> bool:
	var titled: bool = await wait_scene(Door.TITLE, 240)
	mark("title", {"focus": focus_name(), "best": current_scene.best_text() if titled else ""})
	ok_flags["title_focus_start"] = titled and focus_name() == "Start" and current_scene.best_text() == ""
	await frames(150)
	await tap(KEY_DOWN)
	mark("focus-moved", {"focus": focus_name()})
	await frames(45)
	await tap(KEY_UP)
	mark("focus-back", {"focus": focus_name()})
	await frames(40)
	await tap(KEY_ENTER)
	await wait_story(true, 30)
	ok_flags["opening"] = (await read_story(150, "opening")).size() >= 2
	var lv: bool = await wait_scene(Door.LEVEL_1, 120)
	mark("level-1", {})
	ok_flags["level_1"] = lv
	await frames(60)
	ok_flags["cleared"] = await route_level_1()
	await frames(90)
	await tap(KEY_ENTER)
	var boss: bool = await wait_scene(Door.BOSS_ROOM, 120)
	ok_flags["boss_room"] = boss
	await wait_story(true, 30)
	mark("tips-card", {"line": story_line()})
	ok_flags["tips"] = story_line().size() == 2 and str(story_line()[0]) == "Tips"
	await frames(330)
	await tap(KEY_X)
	await frames(10)
	await wait_story(true, 30)
	ok_flags["before"] = (await read_story(150, "before")).size() >= 2
	# The deliberate defeat: walk out into the wolf's path and do nothing.
	var first_room := current_scene
	mark("defeat-attempt", {})
	var died: bool = await stand_and_die(first_room)
	ok_flags["defeated_and_restarted"] = died
	if not died:
		return false
	mark("restarted", {"same_scene_file": scene_path() == Door.BOSS_ROOM})
	ok_flags["no_card_on_restart"] = not story_open()
	var won: Dictionary = await skilled_fight()
	ok_flags.merge(won)
	if not won.get("won", false):
		return false
	await wait_story(true, 150)
	ok_flags["after"] = (await read_story(150, "after")).size() >= 2
	var ended: bool = await wait_scene(Door.END_SCREEN, 120)
	await frames(2)
	var labels := {}
	if ended:
		for n: String in ["FightTime", "BestTime", "NewBest"]:
			labels[n] = current_scene.get_node(n).text
	mark("end-screen", {"labels": labels, "focus": focus_name()})
	ok_flags["end_screen"] = labels
	ok_flags["new_best"] = labels.get("NewBest", "") == "NEW BEST"
	await frames(240)
	await tap(KEY_ENTER)
	var back: bool = await wait_scene(Door.TITLE, 120)
	await frames(1)
	mark("title-again", {"best": current_scene.best_text() if back else "", "focus": focus_name()})
	ok_flags["title_best"] = current_scene.best_text() if back else ""
	await frames(150)
	var save := Fight.parsed(SAVE)
	ok_flags["save_file"] = save
	ok_flags["save_in_scratch"] = ProjectSettings.globalize_path(SAVE).replace("\\", "/").to_lower().begins_with(
		"e:/7270/scratch-appdata/")
	return titled and ok_flags.title_focus_start and ok_flags.opening and lv and ok_flags.cleared and boss \
		and ok_flags.tips and ok_flags.before and ok_flags.no_card_on_restart and ok_flags.after and ended \
		and ok_flags.new_best and back and str(ok_flags.title_best).begins_with("Best time") \
		and save.get("version", 0) == 1 and ok_flags.save_in_scratch


## Level 1, input only, adaptive on positions (the route of tests/front_door.gd, with window-space aiming): hold D; jump
## the pit; past x 640, stop and shoot the small wolf every 20 frames until its HP is 0; hold D to the exit; CLEARED.
## Partway, Esc opens the pause menu: focus moves down and back, Enter on Resume.
func route_level_1(limit := 2400, tour := true) -> bool:
	var lv := current_scene
	var p: Node2D = lv.get_node("Player")
	var w: Node2D = lv.get_node("Level/Wolf")
	var phase := "run"
	var next_cast := -1
	var t := 0
	var paused_once := not tour
	while t < limit:
		var wolf_alive: bool = is_instance_valid(w) and w.hp > 0
		match phase:
			"run":
				if not _held.has(KEY_D):
					key(KEY_D, true)
				if not paused_once and p.global_position.x >= 260.0:
					paused_once = true
					key(KEY_D, false)
					await frames(8)
					await pause_menu_tour()
					key(KEY_D, true)
				if p.global_position.x >= 500.0:
					key(KEY_SPACE, true)
					mark("pit-jump", {"x": p.global_position.x})
					phase = "air"
			"air":
				if p.global_position.x >= 540.0 and _held.has(KEY_SPACE):
					key(KEY_SPACE, false)
				if p.global_position.x >= 640.0 and p.is_on_floor():
					release_all()
					phase = "shoot" if wolf_alive else "exit"
					next_cast = t + 2
					mark("shoot-small-wolf", {})
			"shoot":
				if not wolf_alive:
					click(false)
					mark("small-wolf-down", {})
					phase = "exit"
				elif t == next_cast:
					aim_world(w.global_position + Vector2(0, -16))
				elif t == next_cast + 2:
					click(true)
				elif t == next_cast + 4:
					click(false)
					next_cast = t + 20
			"exit":
				if not _held.has(KEY_D):
					key(KEY_D, true)
				if hud() and str(hud().call("message_text")).begins_with("CLEARED"):
					key(KEY_D, false)
					mark("cleared", {"player_hp": p.get("hp")})
					return true
		await frames(1)
		t += 1
	release_all()
	return false


## The pause menu: Esc opens it (focus on Resume); Down twice, Up twice; Enter on Resume.
func pause_menu_tour() -> void:
	await tap(KEY_ESCAPE)
	await frames(2)
	mark("paused", {"focus": focus_name(), "paused": paused})
	ok_flags["pause_focus_resume"] = paused and focus_name() == "Resume"
	await frames(70)
	for k: Key in [KEY_DOWN, KEY_DOWN, KEY_UP, KEY_UP]:
		await tap(k)
		mark("pause-focus", {"focus": focus_name()})
		await frames(25)
	await frames(20)
	await tap(KEY_ENTER)
	mark("resumed", {"paused": paused})
	ok_flags["resumed"] = not paused


## The deliberate defeat: walk out to STAND_X and stand; the wolf lunges until her HP is gone; the room restarts
## itself (a new boss room instance). Returns true when the new room has started.
func stand_and_die(room: Node) -> bool:
	var p: Node2D = room.get_node("Player")
	for i in 2400:
		if current_scene != room and scene_path() == Door.BOSS_ROOM:
			release_all()
			await frames(2)
			return true
		if is_instance_valid(p) and current_scene == room:
			var x := p.global_position.x
			if x < STAND_X - 2.0 and not _held.has(KEY_D):
				key(KEY_D, true)
			elif x >= STAND_X - 2.0 and _held.has(KEY_D):
				key(KEY_D, false)
			if int(p.get("hp")) <= 0 and not ok_flags.has("defeat_frame"):
				ok_flags["defeat_frame"] = frame
				mark("defeated", {})
		await frames(1)
	release_all()
	return false


## The fight, won with the skills, input only. She walks out from behind the rock (x 345) and casts whenever her
## fireball is ready, so a red wind-up is interrupted (INTERRUPT!). Gold (armoured) wind-ups:
##   the first: one hit while she is still out (ARMOURED), then she steps behind the rock (x 290), which stops the
##   lunge; she may cast once more on the way and once from behind the rock; she comes out on the RECOVER;
##   later ones: one hit if ready, then she holds her fire, stands still facing the wolf, and dashes (Shift) on the
##   first LUNGE tick, through the wolf.
## F3 shows the debug view from the 90th fight frame for 240 frames.
func skilled_fight(limit := 3000) -> Dictionary:
	var room := current_scene
	var p: Player = room.get_node("Player")
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	var t := 0
	var last_state := -1
	var gold := 0
	var plan := "out"     # out: stand at OUT_X; hide: this gold wind-up, behind the rock; dash: stand still, dash
	var in_tel := 0       # frames into the current wind-up
	var hit_this_gold := false
	var cast_from_hiding := false
	var dashed := 0
	var hid := 0
	var dash_hp := -1
	var f3_at := -1
	var cast_phase := 0
	var res := {"won": false, "red_interrupts": 0, "armoured_hits": 0}
	mark("fight-start", {})
	while t < limit:
		await frames(1)
		if paused:
			continue
		t += 1
		var st := wolf.ai_state
		if st == GreatWolf.State.DEAD:
			release_all()
			click(false)
			mark("wolf-dead", {"player_hp": p.hp})
			res["won"] = true
			res["player_hp_end"] = p.hp
			res["dashes"] = dashed
			res["hides"] = hid
			return res
		if p.hp <= 0:
			mark("lost", {})
			return res
		if st != last_state:
			in_tel = 0
			if st == GreatWolf.State.TELEGRAPH and wolf.ai_armoured:
				gold += 1
				plan = "hide" if gold == 1 else "dash"
				hit_this_gold = false
				mark("gold-telegraph", {"n": gold, "plan": plan})
			elif st == GreatWolf.State.TELEGRAPH:
				mark("red-telegraph", {})
			elif st == GreatWolf.State.STAGGER:
				res.red_interrupts += 1
				mark("stagger", {})
			elif st == GreatWolf.State.LUNGE:
				mark("lunge", {"plan": plan, "armoured": wolf.ai_armoured, "px": p.global_position.x,
					"wx": wolf.global_position.x})
			elif st == GreatWolf.State.RECOVER:
				if dash_hp >= 0:
					res["dash_hp_kept"] = p.hp == dash_hp
					res["dash_crossed"] = signf(p.global_position.x - wolf.global_position.x)
					dashed += 1
					dash_hp = -1
					mark("dash-done", {"hp": p.hp, "px": p.global_position.x, "wx": wolf.global_position.x})
				if plan == "hide":
					hid += 1
				plan = "out" if dashed == 0 else "stay"
			last_state = st
		else:
			in_tel += 1
		# The dash: the wind-up lasts 45 ticks and the lunge's first overlap can come on its first tick when the wolf is
		# close, so she steps toward the wolf on the wind-up's 43rd frame and presses Shift on its 44th: the dash
		# (6 ticks, 60 px, the way she moves) is under way when the lunge starts.
		if plan == "dash" and st == GreatWolf.State.TELEGRAPH and wolf.ai_armoured:
			var toward := KEY_D if wolf.global_position.x > p.global_position.x else KEY_A
			if in_tel == 42:
				release_all()
				key(toward, true)
			elif in_tel == 43:
				dash_hp = p.hp
				key(KEY_SHIFT, true)
				mark("dash", {"px": p.global_position.x, "wx": wolf.global_position.x})
		if dash_hp >= 0 and not p.dashing and not _held.has(KEY_SHIFT):
			if _held.has(KEY_D): key(KEY_D, false)
			if _held.has(KEY_A): key(KEY_A, false)
		if _held.has(KEY_SHIFT) and not p.dashing:
			key(KEY_SHIFT, false)
		if f3_at < 0 and t == 90:
			key(KEY_F3, true)
			f3_at = t
			mark("f3-on", {})
		elif f3_at > 0 and t == f3_at + 2:
			key(KEY_F3, false)
		elif f3_at > 0 and t == f3_at + 240:
			key(KEY_F3, true)
			mark("f3-off", {})
		elif f3_at > 0 and t == f3_at + 242:
			key(KEY_F3, false)
		var gold_tel := st == GreatWolf.State.TELEGRAPH and wolf.ai_armoured
		var danger := gold_tel or (st == GreatWolf.State.LUNGE and wolf.ai_armoured)
		# Where to stand.
		var goal := -1.0
		if plan == "out":
			goal = OUT_X
		elif plan == "hide":
			goal = HIDE_X if (danger and (hit_this_gold or in_tel >= 18)) else OUT_X
		elif plan == "stay" and p.global_position.x < OUT_X - 5.0 and p.global_position.x > 250.0:
			goal = OUT_X   # never left standing inside the rock (it would stop her fireballs)
		var x := p.global_position.x
		if goal > 0.0 and not p.dashing and dash_hp < 0:
			var want := 0
			if x < goal - 2.0:
				want = 1
			elif x > goal + 2.0:
				want = -1
			if want != 1 and _held.has(KEY_D): key(KEY_D, false)
			if want != -1 and _held.has(KEY_A): key(KEY_A, false)
			if want == 1 and not _held.has(KEY_D): key(KEY_D, true)
			if want == -1 and not _held.has(KEY_A): key(KEY_A, true)
		# Casting: aim, press, release on three frames.
		if cast_phase == 1:
			click(true)
			cast_phase = 2
		elif cast_phase == 2:
			click(false)
			cast_phase = 0
		elif p.cast_ready and not p.dashing:
			var fire := true
			if gold_tel and hit_this_gold:
				# One hit per gold wind-up; then: from hiding, one cast into the rock; on a dash plan, hold fire.
				fire = plan == "hide" and not cast_from_hiding and absf(x - HIDE_X) < 3.0
				if fire:
					cast_from_hiding = true
					mark("cast-from-hiding", {"px": x})
			elif plan == "hide" and danger and absf(x - HIDE_X) >= 3.0 and hit_this_gold:
				fire = false
			if fire:
				if gold_tel and not hit_this_gold:
					hit_this_gold = true
					res.armoured_hits += 1
				aim_world(wolf.global_position + Vector2(0.0, -28.0))
				cast_phase = 1
	release_all()
	return res


## A new process: the title shows the best time that survived the quit; the 3D Gallery: walk into the rock; Esc back.
func take_relaunch() -> bool:
	var titled: bool = await wait_scene(Door.TITLE, 240)
	await frames(1)
	var best: String = current_scene.best_text() if titled else ""
	mark("title-best-after-relaunch", {"best": best, "focus": focus_name()})
	ok_flags["best_on_title"] = best
	await frames(210)
	await tap(KEY_DOWN)
	mark("gallery-focused", {"focus": focus_name()})
	await frames(40)
	await tap(KEY_ENTER)
	var gal: bool = await wait_scene(Door.GALLERY, 120)
	mark("gallery", {})
	await frames(180)
	var mage: Node3D = null
	for n in current_scene.find_children("*", "CharacterBody3D", true, false):
		mage = n
	key(KEY_D, true)
	var xs := []
	for i in 150:
		await frames(1)
		if mage:
			xs.append(mage.global_position.x)
	key(KEY_D, false)
	mark("gallery-stopped", {"x": xs.back() if not xs.is_empty() else null})
	ok_flags["gallery_stopped_x"] = xs.back() if not xs.is_empty() else null
	await frames(60)
	key(KEY_A, true)
	await frames(60)
	key(KEY_A, false)
	await frames(60)
	await tap(KEY_ESCAPE)
	var back: bool = await wait_scene(Door.TITLE, 120)
	mark("title-again", {"focus": focus_name()})
	await frames(60)
	var stopped := xs.size() > 40 and absf(float(xs.back()) - float(xs[xs.size() - 40])) < 0.01
	ok_flags["gallery_stops"] = stopped
	return titled and best.begins_with("Best time") and gal and stopped and back and focus_name() == "Start"


## Take "chase": from launch, the opening skipped with Esc; level 1 cleared without the pause tour; in the boss room,
## Esc skips the tips card and the before scene. F3 on. She waits behind the rock (hidden) until the patrolling wolf
## is far right (x >= 540), then steps out to x 336, beyond the lunge range: the wolf sees her, pauses, chases, and
## winds up once she is in range; she goes back behind the rock. Once it patrols far right again, she steps out, hits
## it, and goes back behind the rock: the hit chase runs on without sight, and no wind-up starts while she is hidden.
## When it patrols again: F3 off, Esc, Down twice to Title, Enter: the title, focus on Start.
func take_chase() -> bool:
	var titled: bool = await wait_scene(Door.TITLE, 240)
	mark("title", {"focus": focus_name()})
	await frames(40)
	await tap(KEY_ENTER)
	await wait_story(true, 30)
	mark("opening", {"line": story_line()})
	await frames(70)
	await tap(KEY_ESCAPE)
	await frames(3)
	var skipped := not story_open()
	mark("opening-skipped", {"open": story_open()})
	var lv: bool = await wait_scene(Door.LEVEL_1, 120)
	await frames(20)
	var cleared: bool = await route_level_1(2400, false)
	await frames(40)
	await tap(KEY_ENTER)
	var boss: bool = await wait_scene(Door.BOSS_ROOM, 120)
	await wait_story(true, 30)
	mark("tips-card", {"line": story_line()})
	await frames(50)
	await tap(KEY_ESCAPE)
	await frames(4)
	await wait_story(true, 30)
	mark("before-open", {"line": story_line()})
	await frames(50)
	await tap(KEY_ESCAPE)
	await frames(4)
	var skipped_room := not story_open()
	mark("stories-skipped", {"open": story_open()})
	var room := current_scene
	var p: Player = room.get_node("Player")
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	await frames(10)
	await tap(KEY_F3)
	mark("f3-on", {})
	var seen := {}
	var last := -1
	var step := "hide1"   # hide1 -> out1 -> back1 -> hide2 -> out2 -> back2 -> done
	var t := 0
	var hit_hp := -1
	var tel_while_hidden := false
	var hidden_frames := 0
	var cast_phase := 0
	while t < 2400 and step != "done":
		await frames(1)
		t += 1
		var st := wolf.ai_state
		var sname: String = GreatWolf.State.keys()[st]
		if st != last:
			mark("wolf-" + sname.to_lower(), {"step": step, "px": p.global_position.x, "wx": wolf.global_position.x})
			last = st
		seen[step + ":" + sname] = true
		var x := p.global_position.x
		var goal := HIDE_X
		match step:
			"hide1":
				if absf(x - HIDE_X) < 3.0 and wolf.global_position.x >= 540.0 and st == GreatWolf.State.PATROL:
					step = "out1"
					mark("step-out", {"n": 1, "wx": wolf.global_position.x})
			"out1":
				goal = 336.0
				if st == GreatWolf.State.TELEGRAPH:
					step = "back1"
					mark("back-behind-rock", {"n": 1})
			"back1":
				if st == GreatWolf.State.PATROL:
					step = "hide2"
			"hide2":
				if absf(x - HIDE_X) < 3.0 and wolf.global_position.x >= 540.0 and st == GreatWolf.State.PATROL \
						and p.cast_ready:
					step = "out2"
					hit_hp = wolf.ai_hp
					mark("step-out", {"n": 2, "wx": wolf.global_position.x})
			"out2":
				goal = 336.0
				if absf(x - 336.0) < 3.0 and cast_phase == 0:
					aim_world(wolf.global_position + Vector2(0.0, -28.0))
					cast_phase = 1
				if wolf.ai_hp < hit_hp:
					step = "back2"
					mark("hit-landed", {"whp": wolf.ai_hp})
			"back2":
				if absf(x - HIDE_X) < 3.0:
					hidden_frames += 1
					if st == GreatWolf.State.TELEGRAPH:
						tel_while_hidden = true
				if hidden_frames > 30 and st == GreatWolf.State.PATROL:
					step = "done"
					mark("patrol-again", {"wx": wolf.global_position.x})
		if cast_phase == 1:
			click(true)
			cast_phase = 2
		elif cast_phase == 2:
			click(false)
			cast_phase = 3   # one cast only
		if p.hp <= 0:
			mark("lost", {})
			break
		var want := 0
		if x < goal - 2.0:
			want = 1
		elif x > goal + 2.0:
			want = -1
		if want != 1 and _held.has(KEY_D): key(KEY_D, false)
		if want != -1 and _held.has(KEY_A): key(KEY_A, false)
		if want == 1 and not _held.has(KEY_D): key(KEY_D, true)
		if want == -1 and not _held.has(KEY_A): key(KEY_A, true)
	release_all()
	ok_flags["opening_skipped"] = skipped
	ok_flags["room_stories_skipped"] = skipped_room
	ok_flags["sight_chase"] = seen.has("out1:CHASE")
	ok_flags["hit_chase"] = seen.has("back2:CHASE")
	ok_flags["no_windup_while_hidden"] = not tel_while_hidden
	ok_flags["player_hp"] = p.hp
	await frames(60)
	await tap(KEY_F3)
	await frames(20)
	await tap(KEY_ESCAPE)
	await frames(2)
	mark("paused", {"focus": focus_name(), "paused": paused})
	var pause_ok := paused and focus_name() == "Resume"
	await frames(50)
	await tap(KEY_DOWN)
	await frames(25)
	await tap(KEY_DOWN)
	mark("pause-focus", {"focus": focus_name()})
	var on_title := focus_name() == "Title"
	await frames(40)
	await tap(KEY_ENTER)
	var back: bool = await wait_scene(Door.TITLE, 120)
	await frames(1)
	mark("title-again", {"focus": focus_name(), "paused": paused})
	ok_flags["title_from_pause"] = back and focus_name() == "Start" and not paused
	await frames(60)
	return titled and skipped and lv and cleared and boss and skipped_room and ok_flags.sight_chase \
		and ok_flags.hit_chase and ok_flags.no_windup_while_hidden and int(ok_flags.player_hp) > 0 and pause_ok and on_title \
		and ok_flags.title_from_pause


func write_logs() -> void:
	for pair in [["inputs", inputs], ["ticks", rows], ["marks", marks]]:
		var f := FileAccess.open(out_dir.path_join("%s-%s.jsonl" % [take, pair[0]]), FileAccess.WRITE)
		if f == null:
			continue
		for e: Dictionary in pair[1]:
			f.store_line(JSON.stringify(e))
		f.close()
