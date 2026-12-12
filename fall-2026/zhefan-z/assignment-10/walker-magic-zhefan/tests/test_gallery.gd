extends SceneTree
## A10 (CHANGE-BRIEF section 4, the 3D Gallery; revision 2026-12-12 "3D Gallery"), run at 60. From the title (test_mode),
## Down and Enter open the gallery (res://game/gallery.tscn: the A3 prop room instanced, a box collider on the rock, the
## mage as a walkable body). Then, keys through Input.parse_input_event only:
##   - D held: the mage walks right and stops at the rock's collider: the body's right face (x + 0.25) at the rock's
##     left face (x -1.7), so x -1.95, and stays there;
##   - A held: she walks left to the gallery's left limit (x -3.4);
##   - the right arrow held: she stops at the rock again;
##   - Esc: back to the title, focus on Start.
## Run 4 (CHANGE-BRIEF revision 4): also the one line shown on entry (the gallery's info_text(), its visible text).
## Reads only: the mage body's position (the player's position), the current scene, the focus owner, that line.
## From fall-2026/zhefan-z/assignment-10/:
##   APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_gallery.gd 60
## Prints one line per assertion, then "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const Door := preload("res://tests/front_door.gd")
const ROCK_LEFT_FACE := -1.7
const HALF_WIDTH := 0.25
const LEFT_LIMIT := -3.4
const EPS := 0.01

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


## Holds `code` for `n` frames; returns the mage's x every frame.
func hold(code: Key, n: int) -> Array:
	var xs := []
	d.key(code, true)
	for i in n:
		await d.frames(1)
		xs.append(snappedf(mage_x(), 0.0001))
	d.key(code, false)
	await d.frames(2)
	return xs


func mage_x() -> float:
	return (current_scene.get_node("MageBody") as Node3D).global_position.x


func run() -> void:
	d = Door.new(self)
	var t: Node = load(Door.TITLE).instantiate()
	t.save_path = ""
	t.test_mode = true
	root.add_child(t)
	current_scene = t
	await d.frames(3)
	await d.tap(KEY_DOWN)
	await d.tap(KEY_ENTER)
	var opened := await d.wait_scene(Door.GALLERY)
	var x0 := mage_x()
	check("down-and-enter-on-the-title-open-the-gallery", opened and absf(x0 - -2.5) < EPS,
		{"scene": d.scene_path(), "mage_x": x0})
	# Run 4 (CHANGE-BRIEF revision 4): one line on entry says what the gallery shows.
	var info: String = current_scene.call("info_text") if opened else ""
	check("on-entry-one-line-says-it-shows-the-assignment-3-assets-with-3d-collision",
		info.contains("Assignment 3") and info.contains("3D collision") and not info.contains("\n"), {"line": info})

	var right := await hold(KEY_D, 150)
	var stop := ROCK_LEFT_FACE - HALF_WIDTH
	var first_stop := right.find(right.back())
	check("d-walks-right-and-the-rock-collider-stops-her", right[0] > x0 and absf(right.back() - stop) < EPS
		and first_stop < 120 and right.slice(first_stop).all(func(x: float) -> bool: return x == right.back()),
		{"x_start": x0, "x_after_1": right[0], "x_end": right.back(), "expected": stop, "stopped_from_frame": first_stop})

	var left := await hold(KEY_A, 200)
	check("a-walks-left-to-the-left-limit", absf(left.back() - LEFT_LIMIT) < EPS and left[0] < right.back(),
		{"x_end": left.back(), "expected": LEFT_LIMIT})

	var arrow := await hold(KEY_RIGHT, 200)
	check("the-right-arrow-walks-her-back-to-the-rock", absf(arrow.back() - stop) < EPS, {"x_end": arrow.back()})

	await d.tap(KEY_ESCAPE)
	var back := await d.wait_scene(Door.TITLE)
	await d.frames(1)
	check("esc-returns-to-the-title-with-focus-on-start", back and d.focus_name() == "Start",
		{"scene": d.scene_path(), "focus": d.focus_name()})

	d.free_samplers()
	Session.end()
	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
