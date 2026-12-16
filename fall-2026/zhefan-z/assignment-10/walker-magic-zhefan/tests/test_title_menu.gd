extends SceneTree
## A10 (CHANGE-BRIEF section 4, the title screen; failure case 3; revision 2026-12-12 "Menu input"), run at 60.
## The title screen (res://game/title.tscn) as the current scene, driven by key events through Input.parse_input_event:
##   - focus is on Start when the scene starts;
##   - Down and S move focus down, Up and W move it up, and focus stops at both ends; Left and Right do nothing;
##   - Space activates nothing (project.godot's ui_accept has no Space);
##   - the best time shows when the save file the title reads has one, and nothing shows when there is none;
##   - Enter on Quit says goodbye (test_mode: the run is not ended); Enter on Start opens the opening story scene, and
##     after it, level 1; Enter on 3D Gallery opens the gallery.
## Sets, before the title enters the tree: its save_path (a scratch file the test wrote) and test_mode. Loads the title
## again between parts with change_scene_to_file (setting up the next part, not a button).
## Reads only: the focus owner, the current scene, the title's visible label text (best_text(), the Status label), the
## story scene's visible lines. Never calls a button's pressed handler.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_title_menu.gd 60
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const Door := preload("res://tests/front_door.gd")
const Fight := preload("res://tests/save_fight.gd")

var results: Array[Dictionary] = []
var failures := 0
var d: Door


func _initialize() -> void:
	call_deferred("run")


func check(id: String, passed: bool, observed: Dictionary) -> void:
	results.append({"id": id, "status": "PASS" if passed else "FAIL"})
	if not passed:
		failures += 1
	print("%s %s %s" % ["PASS" if passed else "FAIL", id, JSON.stringify(observed)])


func finish() -> void:
	BestTime.path = ""
	Session.end()
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)


## A title screen with its save path and test mode set before it enters the tree, made the current scene.
func open_title(save_path: String) -> Node:
	if current_scene:
		current_scene.queue_free()
		await d.frames(1)
	var t: Node = load(Door.TITLE).instantiate()
	t.save_path = save_path
	t.test_mode = true
	root.add_child(t)
	current_scene = t
	await d.frames(3)
	return t


func status_text(t: Node) -> String:
	return t.get_node("Status").text


func run() -> void:
	check("backstop-on-user-dir-is-not-the-real-folder", Fight.backstop_on(),
		{"user_dir": OS.get_user_data_dir(), "real": Fight.real_user_dir()})
	if not Fight.backstop_on():
		finish()
		return
	d = Door.new(self)
	var dir := Fight.scratch("title")
	var with_best := dir + "/best_time.json"
	Fight.put(with_best, '{"version": 1, "best_ticks": 282}')

	# Part 1: focus, moving, Space, the best time, Quit.
	var t := await open_title(with_best)
	check("focus-on-start-when-the-title-starts", d.focus_name() == "Start", {"focus": d.focus_name()})
	check("best-time-shown-from-the-save-file", t.best_text() == "Best time 4.70 s", {"best": t.best_text()})
	var moves := []
	for k: Key in [KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_UP, KEY_UP, KEY_UP, KEY_S, KEY_S, KEY_S, KEY_W, KEY_W, KEY_W]:
		await d.tap(k)
		moves.append(d.focus_name())
	check("arrows-move-focus-and-stop-at-the-ends", moves.slice(0, 6) ==
		["3DGallery", "Quit", "Quit", "3DGallery", "Start", "Start"], {"after_down_down_down_up_up_up": moves.slice(0, 6)})
	check("w-and-s-move-focus-like-the-arrows", moves.slice(6, 12) ==
		["3DGallery", "Quit", "Quit", "3DGallery", "Start", "Start"], {"after_s_s_s_w_w_w": moves.slice(6, 12)})
	await d.tap(KEY_LEFT)
	var after_left := d.focus_name()
	await d.tap(KEY_RIGHT)
	check("left-and-right-do-not-move-focus", after_left == "Start" and d.focus_name() == "Start",
		{"after_left": after_left, "after_right": d.focus_name()})
	await d.tap(KEY_SPACE)
	await d.frames(3)
	check("space-activates-nothing-on-start", d.scene_path() == Door.TITLE and d.story() == null
		and d.focus_name() == "Start" and not paused, {"scene": d.scene_path(), "story": d.story() != null,
		"focus": d.focus_name()})
	await d.tap(KEY_DOWN)
	await d.tap(KEY_DOWN)
	await d.tap(KEY_SPACE)
	await d.frames(3)
	check("space-activates-nothing-on-quit", status_text(t) == "" and d.focus_name() == "Quit",
		{"status": status_text(t), "focus": d.focus_name()})
	await d.tap(KEY_ENTER)
	await d.frames(2)
	check("enter-on-quit-says-goodbye", status_text(t) == "Goodbye." and d.scene_path() == Door.TITLE,
		{"status": status_text(t), "scene": d.scene_path()})

	# Part 2: no save file, no best time; Enter on Start: the opening scene, then level 1.
	t = await open_title(dir + "/none.json")
	check("no-best-time-when-there-is-no-file", t.best_text() == "" and d.focus_name() == "Start",
		{"best": t.best_text(), "focus": d.focus_name()})
	await d.tap(KEY_ENTER)
	var opened := await d.wait_story(true, 10)
	var line := d.story_line()
	check("enter-on-start-opens-the-opening-scene", opened and line == ["Witch",
		"Paw prints in the frost... and a warm light, far below."] and paused and d.scene_path() == Door.TITLE,
		{"line": line, "paused": paused, "scene": d.scene_path()})
	await d.tap(KEY_ESCAPE)
	var arrived := await d.wait_scene(Door.LEVEL_1)
	check("after-the-opening-scene-level-1-starts", arrived and not paused,
		{"scene": d.scene_path(), "paused": paused})

	# Part 3: Enter on 3D Gallery opens the gallery.
	change_scene_to_file(Door.TITLE)
	await d.wait_scene(Door.TITLE)
	await d.frames(1)
	var focus_back := d.focus_name()
	await d.tap(KEY_DOWN)
	await d.tap(KEY_ENTER)
	var gallery := await d.wait_scene(Door.GALLERY)
	check("enter-on-3d-gallery-opens-the-gallery", focus_back == "Start" and gallery,
		{"focus_on_title": focus_back, "scene": d.scene_path()})

	d.free_samplers()
	finish()
